// The Adjust section of Stint, a component's page and a preset's page: a look's own settings as sliders and switches,
// and its theme with what was changed as code to copy. The build writes a look's settings, each style's own values and the
// code of every stop into adjust/<look>.json, from the same list the running app reads (tool/adjust.dart).

// A look's settings, or null where it has none.
const adjustFiles = new Map();
function adjustFile(name) {
  if (!adjustFiles.has(name)) {
    const loading = fetch(page.root + 'adjust/' + name + '.json', {cache: 'no-cache'}).then(response => {
      if (!response.ok) throw new Error(String(response.status));
      return response.json();
    });
    loading.catch(() => adjustFiles.delete(name));
    adjustFiles.set(name, loading);
  }
  return adjustFiles.get(name);
}

// What was changed, in an address: corner-12_wobble-40.
function readAdjust(text) {
  const values = new Map();
  for (const part of (text || '').split('_')) {
    const at = part.indexOf('-');
    if (at > 0) values.set(part.slice(0, at), part.slice(at + 1));
  }
  return values;
}
const writeAdjust = values => [...values].map(([id, value]) => id + '-' + value).join('_');

// What somebody made of each look, kept for when they come back to it: the style, the palette and what was changed.
const adjustKey = 'flutter-design-systems.adjust';
function keptAdjust(look) {
  try { return JSON.parse(localStorage.getItem(adjustKey))?.[look]; } catch {}
}
function keepAdjust(look, made) {
  try {
    const all = JSON.parse(localStorage.getItem(adjustKey)) || {};
    if (made.adjust) all[look] = made;
    else delete all[look];
    localStorage.setItem(adjustKey, JSON.stringify(all));
  } catch {}
}

function element(tag, className = '', text = '') {
  const made = document.createElement(tag);
  if (className) made.className = className;
  if (text) made.textContent = text;
  return made;
}

// The section on a page. [told] is called with what is changed, as an address writes it, and whether a slider is still
// held.
class AdjustSection {
  constructor(told, cleared = () => {}) {
    this.root = document.querySelector('#adjust');
    this.rows = this.root.querySelector('.adjust-rows');
    this.reset = this.root.querySelector('.adjust-reset');
    this.count = this.root.querySelector('.adjust-count');
    this.copy = this.root.querySelector('.adjust-copy');
    this.told = told;
    this.values = new Map();
    // What has been changed since the section was built.
    this.stay = new Set();
    this.reset.addEventListener('click', () => {
      // The button goes with what it undoes: the focus stays in the section.
      const next = this.root.querySelector('summary, input, .toggle, [role="radio"][tabindex="0"]');
      this.values.clear();
      this.stay.clear();
      cleared();
      told('', false);
      this.draw();
      next?.focus();
    });
    this.copy.querySelector('button').addEventListener('click', event => this.copyTheme(event.currentTarget));
  }

  // Shows the settings of [look] in [style], with [text] changed. [compact] is what the page's own control for the
  // density says, where it has one. A look without settings of its own is not [offered]. On a component's page [on] says
  // which one it is, and whether it is shown on a phone: only what is seen there stands in the section.
  async show({look, style, palette, night, text = '', compact = false, offered, on = null}) {
    this.chosen = {look, style, palette, night, compact, on};
    this.values = readAdjust(text);
    if (!offered || this.drawn !== look) {
      this.data = null;
      this.drawn = null;
      this.stay.clear();
      this.rows.replaceChildren();
      this.copy.hidden = true;
      this.root.hidden = !this.root.querySelector('.adjust-density');
      this.draw();
    }
    if (!offered) {
      this.dropUnknown();
      return this.draw();
    }
    if (!this.data) {
      let data;
      try { data = await adjustFile(look); } catch { return; }
      if (this.chosen.look !== look) return;
      this.data = data;
      this.build();
      this.drawn = look;
    }
    // So may it a style: the app has its default one then.
    if (!this.data.styles[style]) this.chosen.style = 'default';
    this.root.hidden = false;
    this.copy.hidden = false;
    this.dropUnknown();
    this.draw();
  }

  // An address may name a setting that the look doesn't have, or a value that the setting doesn't.
  dropUnknown() {
    const before = this.values.size;
    for (const [id, value] of this.values) {
      const setting = this.data?.settings.find(setting => setting.id === id);
      if (!setting?.values.includes(value)) this.values.delete(id);
    }
    if (this.values.size < before) this.told(writeAdjust(this.values), false);
  }

  // In a window too small for the section and [example] together, by [media], the opened section docks at the window's foot
  // and the example comes up above it. One that isn't folded opens there from [opener] alone.
  dock(media, example, opener) {
    const sheet = this.root.querySelector('.adjust-body') || this.root;
    const small = matchMedia(media);
    let open = false;
    this.opener = opener;
    const place = () => {
      const docked = open && small.matches;
      sheet.classList.toggle('docked', docked);
      document.body.classList.toggle('with-dock', docked);
      // The dock has one head on every page: its name, and Reset at the end.
      if (docked) sheet.querySelector('.sg-head').append(this.reset);
      else if (!opener) sheet.querySelector('.adjust-done').before(this.reset);
      return docked;
    };
    const turn = on => {
      open = on;
      opener?.setAttribute('aria-expanded', on);
      if (!place()) return;
      example()?.scrollIntoView();
      if (opener) sheet.querySelector('input, .toggle, [role="radio"][tabindex="0"]').focus({preventScroll: true});
    };
    const close = () => {
      if (!opener) this.root.open = false;
      turn(false);
      (opener || this.root.querySelector('summary')).focus({preventScroll: true});
    };
    if (opener) opener.addEventListener('click', () => turn(!open));
    else this.root.addEventListener('toggle', () => turn(this.root.open));
    small.addEventListener('change', place);
    this.root.querySelector('.adjust-done').addEventListener('click', close);
    this.root.addEventListener('keydown', event => {
      if (event.key === 'Escape' && sheet.classList.contains('docked')) close();
    });
  }

  build() {
    this.rows.replaceChildren(...this.data.settings.map(setting => {
      const row = element('div', 'adjust-row');
      row.dataset.kind = setting.kind;
      const note = element('small');
      note.id = 'adjust-note-' + setting.id;
      row.append(this[setting.kind](setting), note);
      row.querySelector('[data-setting]').setAttribute('aria-describedby', note.id);
      return row;
    }));
  }

  slider(setting) {
    const field = element('label', 'adjust-slider');
    const shown = element('span', 'adjust-value');
    shown.setAttribute('aria-hidden', 'true');
    const slider = element('input');
    Object.assign(slider, {type: 'range', min: 0, max: setting.values.length - 1, step: 1});
    // Of one scale each step has its name, and the line a mark for it.
    if (setting.names) slider.style.setProperty('--steps', setting.values.length - 1);
    slider.classList.toggle('steps', Boolean(setting.names));
    slider.dataset.setting = setting.id;
    slider.setAttribute('aria-label', setting.name);
    slider.addEventListener('input', () => this.set(setting, setting.values[slider.value], true));
    slider.addEventListener('change', () => this.told(writeAdjust(this.values), false));
    field.append(element('span', '', setting.name), shown, slider);
    return field;
  }

  switch(setting) {
    const frame = element('div', 'toggles');
    const button = element('button', 'toggle', setting.name);
    button.type = 'button';
    button.dataset.setting = setting.id;
    const box = element('i', 'box');
    box.setAttribute('aria-hidden', 'true');
    button.append(box);
    button.addEventListener('click', () => this.set(setting, this.valueOf(setting) === 'on' ? 'off' : 'on'));
    frame.append(button);
    return frame;
  }

  // Two or three stand in one segmented row, more as chips, as the styles do.
  choice(setting) {
    const few = setting.values.length < 4;
    const field = element('div', 'adjust-choice');
    const name = element('span', '', setting.name);
    name.id = 'adjust-' + setting.id;
    const group = element('div', few ? 'segc' : 'chips');
    group.dataset.setting = setting.id;
    group.setAttribute('role', 'radiogroup');
    group.setAttribute('aria-labelledby', name.id);
    group.append(...setting.values.map((value, i) => {
      const option = element('button', few ? 'opt' : 'chip');
      option.type = 'button';
      option.setAttribute('role', 'radio');
      option.dataset.value = value;
      const label = element('span', 'lbl', setting.names[i]);
      label.dataset.t = setting.names[i];
      option.append(label);
      return option;
    }));
    onChoice(group, value => this.set(setting, value));
    field.append(name, group);
    return field;
  }

  // The style's own value of [setting], which may be another in the dark.
  own(setting) {
    const {values, dark = {}} = this.data.styles[this.chosen.style];
    return this.chosen.night && dark[setting.id] || values[setting.id];
  }

  valueOf(setting) {
    return this.values.get(setting.id) ?? this.own(setting);
  }

  // Whether [setting] does nothing beside what is chosen of another one.
  gone(setting) {
    if (!setting.goneWith) return false;
    const [id, value] = setting.goneWith;
    return this.valueOf(this.data.settings.find(other => other.id === id)) === value;
  }

  // When a component's page shows [setting], as site/adjust_acts.json has it: r at rest, o once something is open or
  // while it is used, p only while it is pressed, - never.
  seen(setting) {
    const {on} = this.chosen;
    const acts = on && this.data.acts?.[on.component];
    if (!acts) return 'r';
    return (acts[setting.id] || '----')[(on.phone ? 2 : 0) + (this.chosen.night ? 1 : 0)];
  }

  // The line under [setting]: when it is seen on this page, else what its list says.
  note(setting) {
    const seen = {
      o: 'opens' in this.root.dataset ? 'Once it is open' : 'When it is used',
      p: 'While it is pressed',
      '-': 'Not seen on this page',
    }[this.seen(setting)];
    return seen || setting.note || (this.chosen.on ? '' : setting.where) || '';
  }

  set(setting, value, held = false) {
    if (value === this.own(setting)) this.values.delete(setting.id);
    else this.values.set(setting.id, value);
    this.draw();
    this.told(writeAdjust(this.values), held);
  }

  words(setting, value) {
    if (setting.names) return setting.names[setting.values.indexOf(value)];
    if (value === setting.values[0] && setting.first) return setting.first;
    if (value === setting.values.at(-1) && setting.last) return setting.last;
    return value + (setting.unit || '');
  }

  draw() {
    let changed = this.chosen.compact ? 1 : 0;
    const shown = [];
    for (const setting of this.data?.settings || []) {
      const control = this.rows.querySelector('[data-setting="' + setting.id + '"]');
      const value = this.valueOf(setting);
      const row = control.closest('.adjust-row');
      // What somebody has changed stays in sight, to be taken back, also while it passes the style's own value.
      if (this.values.has(setting.id)) this.stay.add(setting.id);
      row.hidden = this.gone(setting) || this.seen(setting) === '-' && !this.stay.has(setting.id);
      if (row.hidden) continue;
      shown.push(setting);
      const note = row.querySelector('small');
      note.textContent = this.note(setting);
      note.hidden = !note.textContent;
      if (this.values.has(setting.id)) changed++;
      if (setting.kind === 'switch') {
        control.setAttribute('aria-pressed', value === 'on');
      } else if (setting.kind === 'slider') {
        // A style's own number may lie between two stops.
        const nearest = setting.names ? setting.values.indexOf(value) :
          setting.values.reduce((best, stop, i, stops) => Math.abs(stop - value) < Math.abs(stops[best] - value) ? i : best, 0);
        control.value = nearest;
        control.style.setProperty('--at', nearest / (setting.values.length - 1));
        const words = this.words(setting, value);
        control.setAttribute('aria-valuetext', words);
        row.querySelector('.adjust-value').textContent = words;
      } else {
        showChoice(control, value);
      }
    }
    if (this.chosen.on && this.data) {
      this.root.hidden = !shown.length;
      if (this.root.hidden) this.root.open = false;
    }
    this.reset.hidden = changed === 0 && !this.values.size;
    if (this.count) {
      this.count.textContent = changed ? changed + ' changed' : shown.map(setting => setting.name).join(', ');
      this.count.classList.toggle('changed', changed > 0);
    }
    if (this.opener) this.opener.textContent = changed ? 'Adjust, ' + changed + ' changed' : 'Adjust';
  }

  // The code of what is changed: each parameter by its place in the theme.
  changes() {
    const code = {};
    const style = this.data.styles[this.chosen.style];
    for (const setting of this.data.settings) {
      const value = this.values.get(setting.id);
      if (value === undefined || this.gone(setting)) continue;
      Object.assign(code, (style.code[setting.id] || this.data.code[setting.id])[value]);
    }
    if (this.chosen.compact && this.data.compact) code.density = this.data.compact;
    return code;
  }

  // The code that stands in [program] at [changedPlace]; empty where nothing is changed.
  written(program, beside) {
    const changes = Object.entries(this.changes()).map(([path, code]) => [path.split('.'), code]);
    return changes.length ? changedCode(program, changes, this.data.styles[this.chosen.style].objects, beside) : '';
  }

  // The look's whole code in the chosen style and palette, with what is changed.
  async theme() {
    const {look, style, palette} = this.chosen;
    const all = await adjustFile(look + '-code');
    const program = all[style + '/' + palette] || all[style + '/preset'];
    const written = this.written(program.changed, program.beside);
    return (written ? program.changed.replace(changedPlace, () => written) : program.own) + '\n';
  }

  async copyTheme(button) {
    const frame = this.copy.querySelector('pre');
    try {
      const code = this.theme();
      // Safari lets a page write only as it is pressed, so the clipboard gets the code as a promise.
      if (window.ClipboardItem) {
        const plain = code.then(text => new Blob([text], {type: 'text/plain'}));
        await navigator.clipboard.write([new ClipboardItem({'text/plain': plain})]);
      } else {
        await navigator.clipboard.writeText(await code);
      }
      button.textContent = 'Copied';
      setTimeout(() => { button.textContent = 'Copy theme'; }, 1600);
    } catch {
      // Without a clipboard the code stands here to be marked.
      try { frame.querySelector('code').textContent = await this.theme(); } catch { return; }
      frame.hidden = false;
      const range = document.createRange();
      range.selectNodeContents(frame);
      getSelection().removeAllRanges();
      getSelection().addRange(range);
    }
  }
}

// The code for the [changes] of a theme, set as it stands in [program], where the build left a place for it. [objects] are
// those of the theme that have no copyWith, and [beside] what an app without a theme is given with them.
const changedPlace = / ?whatIsChanged\(\)/;
function changedCode(program, changes, objects = {}, beside = []) {
  const {0: place, index: at} = program.match(changedPlace);
  const line = program.slice(program.lastIndexOf('\n', at) + 1, at + place.length - 'whatIsChanged()'.length);
  const after = program.slice(at + place.length).split('\n', 1)[0].length;
  const call = changedCall('', changes, objects);
  call.given.push(...beside.map(codeOf));
  const indent = line.length - line.trimStart().length;
  const own = setCode(call, indent, line.length, after);
  // In brackets of another call, as runApp's, one of several lines stands on lines of its own.
  if (own.includes('\n') && line.endsWith('(')) {
    return '\n' + ' '.repeat(indent + 2) + setCode(call, indent + 2, indent + 2, 1) + ',\n' + ' '.repeat(indent);
  }
  // After an arrow, a call that would stand on several lines takes the next one, if it stands there whole.
  const next = own.includes('\n') && line.endsWith('=> ') && setCode(call, indent + 4, indent + 4, after);
  return next && !next.includes('\n') ? '\n' + ' '.repeat(indent + 4) + next : place.slice(0, -'whatIsChanged()'.length) + own;
}

// The call that gives the object at [path] of the theme its [changes].
function changedCall(path, changes, objects) {
  const made = objects[path];
  const given = new Map(Object.entries(made?.given || {}).map(([name, code]) => [name, codeOf(code)]));
  const inner = new Map();
  for (const [[name, ...rest], code] of changes) {
    if (!rest.length) given.set(name, codeOf(code));
    else inner.set(name, [...(inner.get(name) || []), [rest, code]]);
    if (!given.has(name)) given.set(name, null);
  }
  for (const [name, own] of inner) given.set(name, changedCall(path ? path + '.' + name : name, own, objects));
  return {
    call: made?.call || ['theme', path, 'copyWith'].filter(Boolean).join('.'),
    open: '(',
    given: [...given].map(([name, code]) => ({...code, name})),
    after: made?.after || '',
  };
}

// An expression that can stand on several lines: a call or a list and what it is given, a condition and its two sides, or a
// call of what another call gives. Any other is its text.
function codeOf(text) {
  const named = text.match(/^(\w+): (.*)$/s);
  if (named) return {...codeOf(named[2]), name: named[1]};
  const [, first, then] = text.match(/^(.+\))(\.\w+\(.*\))$/s) || [];
  if (then && [first, then].every(part => inParts(part, [',']).length)) return {text: first, then};
  const [, yes, no] = inParts(text, [' ? ', ' : ']);
  if (no) return {when: text.slice(0, text.indexOf(' ? ')), given: [codeOf(yes), codeOf(no)]};
  const [, call, open, inside] = text.match(/^((?:const )?[\w.?]*)([([])(.+)[)\]]$/s) || [];
  if (!open || (open === '(') !== text.endsWith(')') || open === '(' && !call) return {text};
  const given = inParts(inside, [',']);
  return given.length ? {call, open, given: given.map(part => part.trim()).filter(Boolean).map(codeOf)} : {text};
}

// [text] cut at the [marks] that stand in no brackets: at two marks once each, in turn, at one everywhere. Nothing where a
// bracket closes that isn't open.
function inParts(text, marks) {
  const parts = [''];
  let depth = 0;
  for (let i = 0; i < text.length; i++) {
    const mark = marks.length === 1 ? marks[0] : marks[parts.length - 1];
    if ('([{'.includes(text[i])) depth++;
    else if (')]}'.includes(text[i])) depth--;
    if (depth < 0) return [];
    if (mark && !depth && text.startsWith(mark, i)) {
      parts.push('');
      i += mark.length - 1;
    } else {
      parts[parts.length - 1] += text[i];
    }
  }
  return parts;
}

// How many values [code] is given by name, itself and in all that stands in it; numbers and the like don't count.
function namedIn(code) {
  const given = code.given || [];
  const own = code.open === '(' ? given.filter(part => part.name && !/^-?(\d|null$|true$|false$)/.test(part.text ?? '')).length : 0;
  const inner = given.map(namedIn).reduce((sum, part) => sum + part.own + part.inner, 0);
  return {own, inner};
}

// Whether dart format gives [code] several lines even where it fits on one: a call with more than two values by name, in
// it and in the calls it is given, and a named list of such calls, or of lists.
function splits(code) {
  const {own, inner} = namedIn(code), given = code.given || [];
  const list = part => part.open === '[' || (part.given || []).some(list);
  return given.some(splits) || (code.open === '(' ? own > 0 && inner > 0 && own + inner > 2 :
    code.open === '[' && (given.some(list) || Boolean(code.name) && given.length > 1 && inner > 0));
}

// As dart format sets it: on one line of 80 where it fits, else each part on its own. [room] is what the line needs
// after it.
function setCode(code, indent, column, room) {
  const name = code.name ? code.name + ': ' : '';
  if (code.then && column + name.length + code.text.length + code.then.length + room > 80) {
    return name + code.text + '\n' + ' '.repeat(indent + 4) + code.then;
  }
  if (code.text !== undefined) return name + code.text + (code.then || '');
  const end = (code.open === '[' ? ']' : ')') + (code.after || '');
  const flat = code.given.map(part => setCode(part, 0, -Infinity, 0));
  const short = code.when ? code.when + ' ? ' + flat[0] + ' : ' + flat[1] : code.call + code.open + flat.join(', ') + end;
  if (column === -Infinity || column + name.length + short.length + room <= 80 && !splits(code)) return name + short;
  if (code.when) {
    const line = '\n' + ' '.repeat(indent + 4);
    return name + code.when + ['? ', ': '].map((mark, i) =>
      line + mark + setCode(code.given[i], indent + 6, indent + 6, i ? room : 0)).join('');
  }
  const inner = ' '.repeat(indent + 2);
  return name + code.call + code.open + '\n' + code.given.map(part => inner + setCode(part, indent + 2, indent + 2, 1) + ',\n').join('') +
    ' '.repeat(indent) + end;
}
