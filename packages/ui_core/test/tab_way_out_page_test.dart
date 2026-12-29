// In a browser with semantics on: a Tab that Flutter leaves alone begins behind
// the app, and Shift and Tab before it, so that the browser doesn't go on to
// another of the app's own elements. Run with
// `flutter test --platform chrome test/tab_way_out_page_test.dart`; the Dart VM
// has no page and skips it.
@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

@JS('document')
external _Document get _document;

@JS('window.dispatchEvent')
external bool _dispatch(_KeyEvent event);

extension type _Document._(JSObject _) implements JSObject {
  external _Element? querySelector(String selector);

  external _Element? get activeElement;
}

extension type _Element._(JSObject _) implements JSObject {
  external _Element? closest(String selector);

  external _Element? get nextElementSibling;

  external _Element? get previousElementSibling;

  external String get tagName;

  external void focus();

  external void click();
}

@JS('KeyboardEvent')
extension type _KeyEvent._(JSObject _) implements JSObject {
  external _KeyEvent(String type, _KeyInit init);

  external void preventDefault();
}

extension type _KeyInit._(JSObject _) implements JSObject {
  external factory _KeyInit({String key, bool shiftKey, bool cancelable});
}

// The engine and the part leave timers behind with the page.
Future<void> _leave(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => _document.querySelector('flt-semantics-placeholder')?.click());

  Future<_Element> atSave(WidgetTester tester) async {
    await tester.pumpWidget(
      harness(
        Center(
          child: RawButton(
            onPressed: () {},
            builder: (context, states, _) => const Text('Save'),
          ),
        ),
      ),
    );
    await tester.pump();
    final save = _document.querySelector('flt-semantics-host [tabindex="0"]')!
      ..focus();
    expect(_document.activeElement?.closest('flt-semantics-host'), isNotNull);
    return save.closest('flutter-view')!;
  }

  testWidgets('Tab begins behind the app, and Shift and Tab before it', (
    tester,
  ) async {
    final view = await atSave(tester);
    _dispatch(_KeyEvent('keydown', _KeyInit(key: 'Tab')));
    expect(_document.activeElement, view.nextElementSibling);
    expect(view.nextElementSibling?.tagName, 'SPAN');

    await atSave(tester);
    expect(view.nextElementSibling?.tagName, isNot('SPAN'));
    _dispatch(_KeyEvent('keydown', _KeyInit(key: 'Tab', shiftKey: true)));
    expect(_document.activeElement, view.previousElementSibling);
    await _leave(tester);
  });

  testWidgets('a Tab that was taken moves nothing, nor does another key', (
    tester,
  ) async {
    await atSave(tester);
    final at = _document.activeElement;
    _dispatch(
      _KeyEvent('keydown', _KeyInit(key: 'Tab', cancelable: true))
        ..preventDefault(),
    );
    _dispatch(_KeyEvent('keydown', _KeyInit(key: 'a')));
    expect(_document.activeElement, at);
    await _leave(tester);
  });
}
