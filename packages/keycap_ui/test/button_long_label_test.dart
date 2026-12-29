// A button's words in large text: a long label takes more lines before it is
// cut, and the button grows with it. A short one, and a style's own height,
// stay as they were.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

const _long = 'Download the whole archive again';

Future<void> _app(
  WidgetTester tester,
  Widget button, {
  double scale = 1,
  double width = 328,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(440, 640);
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    KeycapApp(
      home: Center(
        child: SizedBox(
          width: width,
          child: Center(child: button),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _cut(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label)).didExceedMaxLines;

void main() {
  setUpAll(keycapLoadFonts);

  final kinds = <String, Widget Function(Widget label, {Widget? icon})>{
    'cap': (label, {icon}) =>
        KeycapButton(onPressed: () {}, icon: icon, child: label),
    'modifier': (label, {icon}) =>
        KeycapButton.modifier(onPressed: () {}, icon: icon, child: label),
    'accent': (label, {icon}) =>
        KeycapButton.accent(onPressed: () {}, icon: icon, child: label),
    'printed': (label, {icon}) =>
        KeycapButton.text(onPressed: () {}, icon: icon, child: label),
  };

  for (final MapEntry(key: name, value: button) in kinds.entries) {
    testWidgets('$name: a long label is whole at 200 %', (tester) async {
      await _app(tester, button(const Text(_long)), scale: 2);
      expect(_cut(tester, _long), isFalse);
      expect(tester.takeException(), isNull);

      await _app(
        tester,
        button(const Text(_long), icon: const SizedBox.square(dimension: 18)),
        scale: 2,
      );
      expect(_cut(tester, _long), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$name: two lines in a narrow place', (tester) async {
      await _app(tester, button(const Text(_long)), width: 420);
      final one = tester.getSize(find.text(_long)).height;
      await _app(tester, button(const Text(_long)), width: 230);
      expect(_cut(tester, _long), isFalse);
      expect(tester.getSize(find.text(_long)).height, 2 * one);
    });
  }

  testWidgets("a style's own height keeps one line", (tester) async {
    await _app(
      tester,
      KeycapButton(
        onPressed: () {},
        style: KeycapButton.styleFrom(fixedSize: const Size(160, 40)),
        child: const Text(_long),
      ),
    );
    expect(tester.getSize(find.byType(KeycapButton)).height, 40);
    expect(_cut(tester, _long), isTrue);
  });
}
