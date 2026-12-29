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

// A button held in a box, beside nothing.
Widget _held(Widget button, {double? width, required double height}) =>
    ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width ?? double.infinity,
        maxHeight: height,
      ),
      child: button,
    );

// How much of the label's lines stands in the button.
double _lost(WidgetTester tester, String label) {
  final words = tester.renderObject<RenderParagraph>(find.text(label));
  final whole = words.getDryLayout(BoxConstraints(maxWidth: words.size.width));
  return whole.height - words.size.height;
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

    testWidgets('$name: held lower than it would stand, the room round the '
        'words gives way first', (tester) async {
      for (final (scale, height) in const [(1.0, 36.0), (2.0, 60.0)]) {
        for (final icon in const [null, SizedBox.square(dimension: 18)]) {
          await _app(
            tester,
            _held(button(const Text('Save'), icon: icon), height: height),
            scale: scale,
          );
          expect(_lost(tester, 'Save'), 0, reason: '$height at $scale');
        }
      }
    });

    testWidgets('$name: in a low box a long label ends in an ellipsis after '
        'the lines that stand there', (tester) async {
      Future<void> show(double height) => _app(
        tester,
        _held(button(const Text(_long)), width: 230, height: height),
      );
      await show(44);
      expect(_lost(tester, _long), 0);
      expect(_cut(tester, _long), isTrue);
      final one = tester.getSize(find.text(_long)).height;
      // The box grows, and the second line comes back.
      await show(200);
      expect(_lost(tester, _long), 0);
      expect(_cut(tester, _long), isFalse);
      expect(tester.getSize(find.text(_long)).height, 2 * one);
      await show(44);
      expect(tester.getSize(find.text(_long)).height, one);
      expect(_cut(tester, _long), isTrue);
    });

    testWidgets('$name: a row as high as its highest measures the button as it '
        'stands', (tester) async {
      await _app(tester, button(const Text(_long)), width: 230);
      final alone = tester.getSize(find.byType(KeycapButton));
      await _app(
        tester,
        IntrinsicHeight(child: button(const Text(_long))),
        width: 230,
      );
      expect(tester.getSize(find.byType(KeycapButton)), alone);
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
