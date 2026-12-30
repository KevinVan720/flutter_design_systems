// Checks what a frame of Stint costs a browser to draw, in every look and, on a phone, in every preset: while a page
// scrolls, and while one writes.
//
// Three things are counted, for each frame that is drawn:
//
// - Passes: how often the engine goes over to another surface and draws there. A blur of what lies behind takes several,
//   a soft shadow that isn't a plain rounded box's too, and a phone's graphics card hands its whole picture over each
//   time.
// - Screens: the area it draws into in these passes, as a multiple of the window's.
// - Pictures, for each step of a wheel: without WebAssembly the engine works a plain round box out on the graphics card.
//   Any other outline it clips to, fills or blurs (a cut or an eased corner, an outline with a hole) it first draws on
//   the processor and hands over as a picture, again for every place a scroll takes it to: a slow scroll, and memory that
//   fills.
//
// The page is scrolled through a first time before anything is counted, and every step is drawn before the next is
// turned. The graphics card's own work is left out: a machine without one takes seconds for a frame, and nothing here is
// a speed. The page's clocks stand still for the same reason: an agent of Stint that finishes its work 24 seconds after
// the app opened did so in the middle of the scroll on one machine and after it on another.
//
// Usage, from the repository root, after `bash site/tool/build.sh`:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium-headless-shell
//   python3 site/tool/serve.py &
//   node site/tool/drawing_cost_test.mjs [--base URL] [--looks a,b] [--presets] [--browser path/to/chrome] [--jobs 3]
//
// It exits with 1 when a look goes past its limit, and prints every look's count.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium, devices} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    looks: {type: 'string'},
    // Every preset too, on the phone.
    presets: {type: 'boolean', default: false},
    // Where to write every count, as JSON.
    out: {type: 'string'},
    browser: {type: 'string'},
    // How many windows are counted at a time.
    jobs: {type: 'string', default: '3'},
  },
});
const base = args.base.endsWith('/') ? args.base : args.base + '/';
const lookData = JSON.parse(fs.readFileSync(new URL('../looks.json', import.meta.url)));
const looks = Object.keys(lookData).filter(look => !args.looks || args.looks.split(',').includes(look));

const WINDOWS = {
  // Stint draws its parts for a finger, as on a phone: a narrow window on a computer keeps those for a mouse.
  phone: {...devices['Pixel 7'], viewport: {width: 402, height: 780}, deviceScaleFactor: 3},
  desktop: {viewport: {width: 1440, height: 900}, deviceScaleFactor: 2},
};
// What a phone draws at most for a frame, on average, so that it scrolls without a stutter and a letter stands as soon
// as it is typed.
const SCROLLED = {passes: 12, screens: 2.5};
const TYPED_IN = {passes: 5};
// Who may be over these, and why: by look, or by look and preset ('frosted/clear'), what is allowed instead.
const COSTLY = {
  // The two blurs in its head and those of its round buttons are of different widths, and share no picture.
  hyper: {scrolled: {passes: 20}},
  // Flutter's own bars, which blur what is behind each by itself.
  cupertino: {scrolled: {screens: 3}, 'typed in': {passes: 12}},
  // Its glass bends what is behind it. An iPhone Air draws 60 frames a second at 12 passes.
  liquid_glass: {'typed in': {passes: 9}},
  // The glow of its screen, which is the point of it: the whole window is blurred for each frame.
  'terminal/phosphor': {scrolled: {screens: 4}, 'typed in': {passes: 9}},
};
// The most pictures for a step of the wheel, by look: [phone, desktop]. One is room for a word drawn at a new size. The
// looks named here draw outlines that are no round box (a hand-drawn line, a key's side walls), and have about one more
// than GitHub's machines count: lower a limit once one draws fewer. A Mac counts fewer (Comic 1.7 and 0.9, where GitHub
// counts 3.7 and 1.5); why isn't known yet.
const MOST = {
  appliance: [1, 3],
  // Today's speech bubbles, their paper and their line. The wheel still scrolls at 16.7 ms a frame at the median and
  // the 95th percentile (1440 × 900 at 2x), 3 frames of 592 took over 25 ms. To lower in the next version, with
  // bubbles the graphics card draws, as it draws Sketch's lines.
  comic: [5, 3],
  // The shadows of the small keys on Today's check boxes.
  keycap: [1, 2],
  // The timer's wavy disc, at 16.7 ms a frame, too; 1 frame of 446 took over 25 ms. To lower in the next version.
  material_expressive: [3, 3],
  // Its scroll bar, which is drawn by hand.
  sketch: [1, 2],
  // 3.4 to 5.3 are counted, fewer on a slow machine.
  studio: [8, 8],
};
const LOAD_MS = 90000;
// How long a step of the wheel or a letter may take to be drawn. None is, at the page's end.
const STEP_MS = 3000;

const browser = await chromium.launch({...(args.browser ? {executablePath: args.browser} : {})});

// Where Stint in [look] is opened on [page].
const address = (look, page) =>
  `${base}${lookData[look].wasm ? 'examples-wasm' : 'examples'}/?stint=${look}&page=${page}&theme=day`;

// Stint in [look] on [page] in a window of its own, with what it draws counted in window.drawing.
async function open(look, size, page) {
  const tab = await browser.newPage(WINDOWS[size]);
  await tab.addInitScript(() => {
    const seen = window.drawing = {pictures: 0, frames: 0, passes: 0, area: 0, at: 0, still: false};
    // Dart's periodic timers are the browser's.
    const every = window.setInterval;
    window.setInterval = (call, ...rest) => every((...values) => {
      if (!seen.still) call(...values);
    }, ...rest);
    // Whether what is drawn next begins a frame, and whether it begins a pass.
    let frame = true, pass = true;
    const tick = () => {
      frame = true;
      requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
    const gl = WebGL2RenderingContext.prototype;
    for (const name of ['texImage2D', 'texSubImage2D']) {
      const upload = gl[name];
      gl[name] = function (...values) {
        // Room made for a picture to come hands none over: its last value is null.
        if (values.length > 6 && values.at(-1)) seen.pictures++;
        return upload.apply(this, values);
      };
    }
    // What is drawn into, on each canvas: the whole surface, or the part a scissor leaves of it.
    const canvases = new Map();
    const stateOf = canvas => {
      if (!canvases.has(canvas)) canvases.set(canvas, {surface: null, whole: null, part: null, cut: false});
      return canvases.get(canvas);
    };
    let covered = 0;
    const watch = (name, note) => {
      const call = gl[name];
      gl[name] = function (...values) {
        note(stateOf(this), ...values);
        return call.apply(this, values);
      };
    };
    watch('bindFramebuffer', (state, _, next) => {
      pass ||= next !== state.surface;
      state.surface = next;
    });
    watch('viewport', (state, x, y, width, height) => {
      state.whole = width * height;
    });
    watch('scissor', (state, x, y, width, height) => {
      state.part = width * height;
    });
    watch('enable', (state, what) => {
      state.cut ||= what === gl.SCISSOR_TEST;
    });
    watch('disable', (state, what) => {
      state.cut &&= what !== gl.SCISSOR_TEST;
    });
    // Noted, and not drawn: the pictures are handed over all the same.
    for (const name of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced',
      'drawRangeElements']) {
      gl[name] = function () {
        if (frame) {
          seen.frames++;
          seen.at = performance.now();
          pass = true;
          frame = false;
        }
        const state = stateOf(this);
        const whole = state.whole ?? this.drawingBufferWidth * this.drawingBufferHeight;
        const area = state.cut ? Math.min(whole, state.part ?? whole) : whole;
        if (pass) {
          pass = false;
          seen.passes++;
          covered = 0;
        }
        // A pass counts with the largest part it draws into.
        if (area > covered) {
          seen.area += area - covered;
          covered = area;
        }
      };
    }
  });
  await tab.goto(address(look, page));
  await tab.waitForFunction(() => window.drawing.frames > 3, null, {timeout: LOAD_MS});
  await tab.waitForTimeout(3000);
  // From here on Stint's day stands still, whatever is asked of the page and however long it takes.
  await tab.evaluate(() => {
    window.drawing.still = true;
  });
  return tab;
}

const letClocksRun = tab => tab.evaluate(() => {
  window.drawing.still = false;
});

// Does [act], and waits until it is drawn: false when nothing is.
async function drawn(tab, act) {
  const before = await tab.evaluate(() => window.drawing.frames);
  await act();
  return tab.waitForFunction(n => window.drawing.frames > n, before, {timeout: STEP_MS}).then(() => true, () => false);
}

// The counts from now on start at none.
const restart = tab => tab.evaluate(() => {
  Object.assign(window.drawing, {pictures: 0, frames: 0, passes: 0, area: 0});
});

// What a frame took since then.
async function perFrame(tab, size) {
  const {frames, passes, area, pictures} = await tab.evaluate(() => window.drawing);
  const {viewport: {width, height}, deviceScaleFactor: scale} = WINDOWS[size];
  return {passes: passes / frames, screens: area / frames / (width * height * scale * scale), pictures};
}

// Changes Stint to [preset] by day or by night ([theme]), as the docs' page does, and waits until it stands still.
async function change(tab, preset, theme) {
  await tab.evaluate(params => postMessage({type: 'stint-options', params}, location.origin), {preset, theme});
  await tab.waitForTimeout(500);
  await tab.waitForFunction(() => performance.now() - window.drawing.at > 400, null, {timeout: STEP_MS}).catch(() => {});
}

// Scrolls Today with a finger on the phone and a wheel on the desktop, the page's clocks held or [running]: as [deep] and
// as fast as a finger goes in one sweep, for what a frame takes, or a few times down and back in steps no two of which end
// at the same place, for the pictures.
// No two sweeps take the same steps: the engine keeps a shadow it has blurred, and would find it again where it has been.
let sweeps = 0;
async function scroll(tab, size, deep, running) {
  const {width, height} = WINDOWS[size].viewport;
  const x = width * 0.6;
  const sweep = 11.6 + 0.0713 * (sweeps++ % 13);
  let by;
  let finger;
  if (size === 'phone') {
    // The finger stays down, and first leaves the place where it may still mean a tap.
    let y = height * 0.88;
    finger = await tab.context().newCDPSession(tab);
    const touch = (type, touchPoints) => finger.send('Input.dispatchTouchEvent', {type, touchPoints});
    await touch('touchStart', [{x, y}]);
    by = step => touch('touchMove', [{x, y: y -= step}]);
    await by(20);
    await by(5);
  } else {
    await tab.mouse.move(x, height * 0.6);
    by = step => tab.mouse.wheel(0, step);
  }
  const go = async (steps, step) => {
    let gone = 0;
    while (gone < steps && await drawn(tab, () => by(step))) gone++;
    return gone;
  };
  const thereAndBack = async (steps, step) => {
    const down = await go(steps, step);
    return down + await go(down, -step);
  };
  if (running) await letClocksRun(tab);
  try {
    if (!deep) await thereAndBack(12, 23.4);
    await restart(tab);
    const turned = await (deep ? go(50, sweep) : thereAndBack(16, 17.3));
    if (turned < 10) throw new Error(`only ${turned} steps were drawn: Today didn't scroll`);
    const found = await perFrame(tab, size);
    if (deep) await by(-sweep * turned);
    return {...found, pictures: found.pictures / turned};
  } finally {
    // Lifted at rest: no swing follows.
    if (finger) {
      await tab.waitForTimeout(100);
      await by(0);
      await finger.send('Input.dispatchTouchEvent', {type: 'touchEnd', touchPoints: []});
      await finger.detach();
    }
  }
}

// Where a finger finds the field of a chat, by what a screen reader is told. In a visit of its own: the one whose frames
// are counted is a plain one.
async function chatField(look) {
  const tab = await browser.newPage({...WINDOWS.phone, deviceScaleFactor: 1});
  try {
    await tab.goto(address(look, 'chat') + '&a11y=1');
    const box = await tab.locator('textarea, input').last().boundingBox({timeout: LOAD_MS});
    return [box.x + 40, box.y + box.height / 2];
  } finally {
    await tab.close();
  }
}

// Ten letters in a chat, whose [field] is there, the page's clocks held or [running].
async function write(tab, field, running) {
  await tab.touchscreen.tap(...field);
  await tab.waitForTimeout(800);
  if (running) await letClocksRun(tab);
  await tab.keyboard.type('T');
  await tab.waitForTimeout(300);
  await restart(tab);
  let letters = 0;
  let missed = 0;
  for (const letter of 'he sign is') {
    // Written to its end all the same: what is written is what is deleted.
    if (missed > 2) await tab.keyboard.type(letter);
    else if (await drawn(tab, () => tab.keyboard.type(letter))) letters++;
    else missed++;
  }
  const found = await perFrame(tab, 'phone');
  for (let i = 0; i < 11; i++) await tab.keyboard.press('Backspace');
  if (letters < 8) throw new Error(`only ${letters} letters were drawn: the chat's field didn't take them`);
  return found;
}

let failed = 0;
const all = [];
function tell(look, size, preset, doing, found, limits, notes) {
  const over = Object.keys(limits).filter(what => found[what] > limits[what]);
  if (over.length) failed++;
  const name = preset === 'default' ? look : `${look}/${preset}`;
  const counts = Object.entries(limits).map(([what, most]) => `${found[what].toFixed(1)} ${what}, at most ${most}`);
  console.log(`${over.length ? 'FAIL' : 'ok  '} ${name} ${size}, ${doing}: ${counts.join('; ')}${[...notes].map(note => ` (${note})`).join('')}`);
  all.push({look, preset, size, doing, ...found, notes: [...notes]});
}
function lost(look, size, doing, error) {
  failed++;
  console.log(`FAIL ${look} ${size}, ${doing}: ${error.message.split('\n')[0]}`);
}

// Now and then a page, which isn't really drawn here, takes a step or a letter and draws no more until a clock ticks. One
// that stops is counted again with its clocks running. What [count] finds, and a word on how.
async function steadily(tab, count) {
  try {
    return [await count(false), ''];
  } catch {
    return [await count(true), 'its clocks running'];
  } finally {
    await tab.evaluate(() => {
      window.drawing.still = true;
    });
  }
}

// What [count] finds in a look on the phone: as it comes and, when asked for, in every preset, the dearer of day and
// night. A page that has just opened or changed may first make pictures of what it will draw again and again (glass over
// what stands still), one at a time while nothing moves: what is over its limit is counted again once it has rested.
async function onPhone(tab, look, doing, limits, count) {
  const presets = args.presets ? Object.keys(lookData[look].styles ?? {}) : [];
  for (const preset of new Set(['default', ...presets])) {
    const most = {...limits, ...COSTLY[look]?.[doing], ...COSTLY[`${look}/${preset}`]?.[doing]};
    const over = counts => Object.keys(most).some(what => counts[what] > most[what]);
    const found = {passes: 0, screens: 0};
    const notes = new Set();
    for (const theme of ['day', 'night']) {
      if (preset !== 'default' || theme !== 'day') await change(tab, preset, theme);
      let [counts, note] = await steadily(tab, count);
      if (over(counts)) notes.add(`${counts.passes.toFixed(1)} before it had rested`);
      for (const rest of [6000, 12000]) {
        if (!over(counts)) break;
        await tab.waitForTimeout(rest);
        [counts, note] = await steadily(tab, count);
      }
      if (note) notes.add(note);
      for (const what of Object.keys(found)) found[what] = Math.max(found[what], counts[what]);
    }
    tell(look, 'phone', preset, doing, found, most, notes);
  }
}

async function today(look, size) {
  const tab = await open(look, size, 'today');
  try {
    if (!lookData[look].wasm) {
      const [found, note] = await steadily(tab, running => scroll(tab, size, false, running));
      const most = MOST[look]?.[Object.keys(WINDOWS).indexOf(size)] ?? 1;
      tell(look, size, 'default', 'scrolled step by step', found, {pictures: most}, note ? [note] : []);
    }
    if (size === 'phone') await onPhone(tab, look, 'scrolled', SCROLLED, running => scroll(tab, size, true, running));
  } finally {
    await tab.close();
  }
}

async function chat(look) {
  const field = await chatField(look);
  const tab = await open(look, 'phone', 'chat');
  try {
    await onPhone(tab, look, 'typed in', TYPED_IN, running => write(tab, field, running));
  } finally {
    await tab.close();
  }
}

const todo = looks.flatMap(look => [
  ...Object.keys(WINDOWS).filter(size => size === 'phone' || !lookData[look].wasm)
    .map(size => [look, size, 'scrolled', () => today(look, size)]),
  [look, 'phone', 'typed in', () => chat(look)],
]);
await Promise.all(Array.from({length: Number(args.jobs)}, async () => {
  for (let next = todo.shift(); next; next = todo.shift()) {
    const [look, size, doing, count] = next;
    await count().catch(error => lost(look, size, doing, error));
  }
}));
await browser.close();
if (args.out) fs.writeFileSync(args.out, JSON.stringify(all, null, 1));
console.log(failed ? `${failed} counts are past their limit` : 'every look draws within its limit');
process.exitCode = failed ? 1 : 0;
