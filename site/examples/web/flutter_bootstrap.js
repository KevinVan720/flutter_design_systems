{{flutter_js}}
{{flutter_build_config}}

// What the app loads lies beside this script, also where build.sh put it all in a folder of its own.
const here = new URL('.', document.currentScript.src).href;
const config = {
  entrypointBaseUrl: here,
  assetBase: here,
  // build.sh writes the address of the CanvasKit that all apps of the site share here.
  canvasKitBaseUrl: here + 'canvaskit/',
  // Flutter runs a WebAssembly build in Chrome by itself, and in Safari when asked. Firefox is not asked: without
  // isolation headers, which GitHub Pages doesn't send, it is slower there than the JavaScript build.
  wasmAllowList: { webkit: true },
};
// A preview opened by itself fills the page, so that Flutter hears of a phone's keyboard: it takes no notice of one for an
// app in an element. With a width in its address it has an element that wide, in native pixels even in a smaller browser.
const wide = () => {
  const width = new URLSearchParams(location.hash.split('?')[1]).get('width');
  return ['390', '1440'].includes(width) ? width + 'px' : null;
};
if (window === window.parent) {
  const width = wide();
  if (width) {
    const host = document.createElement('div');
    host.id = 'preview';
    host.style.width = width;
    document.body.append(host);
    config.hostElement = host;
  } else {
    // Light or dark from the start, as the app will be: it brings its own colour with its first frame.
    const asked = new URLSearchParams(location.search.slice(1) + '&' + (location.hash.split('?')[1] ?? ''));
    const theme = asked.get('brightness') ?? asked.get('theme');
    document.documentElement.style.colorScheme = ['night', 'dark'].includes(theme) ? 'dark'
      : theme || !asked.has('stint') ? 'light' : 'light dark';
  }
  // The app can't move from the page into an element, or back.
  window.addEventListener('hashchange', () => {
    const now = wide();
    if (Boolean(now) !== Boolean(width)) location.reload();
    else if (now) config.hostElement.style.width = now;
  });
}
// Stint's Chinese is Simplified, and the engine picks its font for Chinese by the browser's language: a browser set to
// Japanese, Korean or Traditional Chinese would draw some of the characters in those forms.
if (/^(ja|ko|zh)\b/i.test(navigator.language)) Object.defineProperty(navigator, 'language', { value: 'zh-CN' });
_flutter.loader.load({ config });
