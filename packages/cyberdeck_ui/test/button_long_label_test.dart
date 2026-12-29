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
Finder _saying(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText &&
      widget.text.toPlainText().toLowerCase() == label.toLowerCase(),
);

final _words = _saying(_long);

// A button held in a box, beside nothing.
Widget _held(Widget button, {double? width, required double height}) =>
    ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width ?? double.infinity,
        maxHeight: height,
      ),
      child: button,
    );

// How much of the words' lines does not stand in the button.
double _lost(WidgetTester tester, Finder words) {
  final drawn = tester.renderObject<RenderParagraph>(words);
  final whole = drawn.getDryLayout(BoxConstraints(maxWidth: drawn.size.width));
  return whole.height - drawn.size.height;
}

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

    testWidgets('$name: held lower than it would stand, the room round the '
        'words gives way first', (tester) async {
      for (final scale in const [1.0, 2.0]) {
        for (final icon in const [null, SizedBox.square(dimension: 18)]) {
          final save = button(const Text('Save'), icon: icon);
          await _app(tester, save, scale: scale);
          final line = tester.getSize(_saying('Save')).height;
          await _app(tester, _held(save, height: line + 6), scale: scale);
          expect(_lost(tester, _saying('Save')), 0, reason: 'at $scale');
        }
      }
    });

    testWidgets('$name: in a low box a long label ends in an ellipsis after '
        'the lines that stand there', (tester) async {
      final width = 210.0;
      await _app(tester, button(const Text(_long)), width: 420);
      final one = tester.getSize(_words).height;
      Future<void> show(double height) => _app(
        tester,
        _held(button(const Text(_long)), width: width, height: height),
      );
      await show(one + 6);
      expect(_lost(tester, _words), 0);
      expect(_cut(tester), isTrue);
      expect(tester.getSize(_words).height, one);
      // The box grows, and the second line comes back.
      await show(200);
      expect(_lost(tester, _words), 0);
      expect(_cut(tester), isFalse);
      expect(tester.getSize(_words).height, 2 * one);
      await show(one + 6);
      expect(tester.getSize(_words).height, one);
      expect(_cut(tester), isTrue);
    });

    testWidgets('$name: a row as high as its highest measures the button as it '
        'stands', (tester) async {
      final width = 210.0;
      await _app(tester, button(const Text(_long)), width: width);
      final alone = tester.getSize(find.byType(CyberdeckButton));
      await _app(
        tester,
        IntrinsicHeight(child: button(const Text(_long))),
        width: width,
      );
      expect(tester.getSize(find.byType(CyberdeckButton)), alone);
    });
  }

  testWidgets("a style's own height keeps the lines it holds", (tester) async {
    for (final (height, lines) in const [(32.0, 1), (40.0, 2)]) {
      await _app(
        tester,
        CyberdeckButton(
          onPressed: () {},
          style: CyberdeckButton.styleFrom(fixedSize: Size(160, height)),
          child: const Text(_long),
        ),
      );
      expect(tester.getSize(_words).height, lines * 20);
      expect(_lost(tester, _words), 0);
      expect(_cut(tester), isTrue);
    }
  });
}
