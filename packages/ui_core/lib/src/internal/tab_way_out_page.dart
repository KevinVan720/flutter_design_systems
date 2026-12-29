/// The page's side of tab_way_out.dart, on the web.
library;

import 'dart:js_interop';

@JS('window')
external _Window get _window;

@JS('document')
external _Document get _document;

extension type _Window._(JSObject _) implements JSObject {
  external void addEventListener(String type, JSFunction listener);
}

extension type _Document._(JSObject _) implements JSObject {
  external _Element? get activeElement;

  external _Element createElement(String tag);

  // Set once the way is open: a hot restart starts the Dart side again on the
  // same page.
  @JS('uiCoreTabWayOut')
  external JSBoolean? tabWayOut;
}

extension type _Element._(JSObject _) implements JSObject {
  external _Element? closest(String selector);

  external void setAttribute(String name, String value);

  external void before(_Element element);

  external void after(_Element element);

  external void focus(_FocusOptions options);

  external void remove();

  external void addEventListener(String type, JSFunction listener);
}

extension type _FocusOptions._(JSObject _) implements JSObject {
  external factory _FocusOptions({bool preventScroll});
}

extension type _Key._(JSObject _) implements JSObject {
  external String get key;

  external bool get shiftKey;

  external bool get altKey;

  external bool get ctrlKey;

  external bool get metaKey;

  external bool get defaultPrevented;
}

/// Hears each key on its way back up, once for the page's life. The engine hears
/// it on its way down, and prevents one that Flutter took.
void openTabWayOut() {
  final document = _document;
  if (document.tabWayOut?.toDart ?? false) return;
  document.tabWayOut = true.toJS;
  _window.addEventListener('keydown', _heard.toJS);
}

void _heard(_Key event) {
  if (event.defaultPrevented ||
      event.key != 'Tab' ||
      event.altKey ||
      event.ctrlKey ||
      event.metaKey) {
    return;
  }
  // Without semantics the focus is on the view itself, and the browser finds
  // its own way out.
  final at = _document.activeElement?.closest('flt-semantics-host');
  final view = at?.closest('flutter-view');
  if (view == null) return;
  // The browser goes on from an empty element beside the view, once every
  // listener has had the key.
  final edge = _document.createElement('span')
    ..setAttribute('tabindex', '-1')
    ..setAttribute('aria-hidden', 'true')
    ..setAttribute('style', 'position:fixed;outline:none');
  event.shiftKey ? view.before(edge) : view.after(edge);
  edge
    ..focus(_FocusOptions(preventScroll: true))
    ..addEventListener('blur', ((JSObject _) => edge.remove()).toJS);
}
