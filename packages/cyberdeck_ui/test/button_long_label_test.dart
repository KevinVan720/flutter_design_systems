// A button's words in a narrow place and in large text: a long label takes more
// lines before it is cut, and the button grows with it. A short one, and a
// style's own height, stay as they were.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
    CyberdeckApp(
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

// The words as drawn, as given or in capitals.
final _words = find.byWidgetPredicate(
  (widget) =>
      widget is RichText &&
      widget.text.toPlainText().toLowerCase() == _long.toLowerCase(),
);

bool _cut(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(_words).didExceedMaxLines;

void main() {
  setUpAll(cyberdeckLoadFonts);

  final kinds = <String, Widget Function(Widget label, {Widget? icon})>{
    'framed': (label, {icon}) =>
        CyberdeckButton(onPressed: () {}, icon: icon, child: label),
    'primary': (label, {icon}) =>
        CyberdeckButton.primary(onPressed: () {}, icon: icon, child: label),
    'text': (label, {icon}) =>
        CyberdeckButton.text(onPressed: () {}, icon: icon, child: label),
  };

  for (final MapEntry(key: name, value: button) in kinds.entries) {
    testWidgets('$name: a long label is whole at 200 %', (tester) async {
      await _app(tester, button(const Text(_long)), scale: 2);
      expect(_cut(tester), isFalse);
      expect(tester.takeException(), isNull);

      await _app(
        tester,
        button(const Text(_long), icon: const SizedBox.square(dimension: 18)),
        scale: 2,
      );
      expect(_cut(tester), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$name: two lines in a narrow place', (tester) async {
      await _app(tester, button(const Text(_long)), width: 420);
      final one = tester.getSize(_words).height;
      await _app(tester, button(const Text(_long)), width: 210);
      expect(_cut(tester), isFalse);
      expect(tester.getSize(_words).height, 2 * one);
    });

    testWidgets('$name: one line keeps its height', (tester) async {
      await _app(tester, button(const SizedBox(width: 40, height: 4)));
      final own = tester.getSize(find.byType(CyberdeckButton).first).height;
      await _app(tester, button(const Text('Save')));
      expect(tester.getSize(find.byType(CyberdeckButton).first).height, own);
    });
  }

  testWidgets("a style's own height keeps one line", (tester) async {
    await _app(
      tester,
      CyberdeckButton(
        onPressed: () {},
        style: CyberdeckButton.styleFrom(fixedSize: const Size(160, 40)),
        child: const Text(_long),
      ),
    );
    expect(tester.getSize(_words).height, lessThan(30));
    expect(_cut(tester), isTrue);
  });
}
