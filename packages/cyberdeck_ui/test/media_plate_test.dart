// The plate a frame shows without its picture: its sign and its words stand in the
// middle and fit into it, also where the words are large and the frame small.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';

Future<void> _show(
  WidgetTester tester, {
  required Size size,
  double scale = 1,
  String words = 'A map of the walk',
}) async {
  await tester.pumpWidget(
    CyberdeckApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Center(
          child: SizedBox.fromSize(
            size: size,
            child: CyberdeckMedia(
              semanticLabel: words,
              aspectRatio: size.aspectRatio,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Each line of the plate's words, on the screen.
List<Rect> _lines(WidgetTester tester) {
  final words = tester.renderObject<RenderParagraph>(
    find.descendant(
      of: find.byType(CyberdeckMedia),
      // Not its sign, a letter of an icon font.
      matching: find.byWidgetPredicate(
        (widget) => widget is RichText && widget.text.toPlainText().length > 2,
      ),
    ),
  );
  // Word by word: the space a line ends in is none of it.
  final boxes = [
    for (final word in RegExp(r'\S+').allMatches(words.text.toPlainText()))
      ...words.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      ),
  ];
  final toScreen = words.getTransformTo(null);
  final lines = <double, Rect>{};
  for (final box in boxes) {
    final rect = box.toRect();
    lines.update(
      rect.top.roundToDouble(),
      (line) => line.expandToInclude(rect),
      ifAbsent: () => rect,
    );
  }
  return [
    for (final line in lines.values) MatrixUtils.transformRect(toScreen, line),
  ];
}

void main() {
  for (final (size, scale, words) in const [
    (Size(156, 88), 1.0, 'A map of the walk'),
    (Size(156, 88), 2.0, 'A map of the walk'),
    (Size(156, 88), 3.0, 'A map of the walk along the river'),
    (Size(72, 40), 2.0, 'Neighbourhood'),
  ]) {
    testWidgets('in ${size.width.round()} x ${size.height.round()} at text '
        '$scale: $words', (tester) async {
      await _show(tester, size: size, scale: scale, words: words);
      expect(tester.takeException(), isNull);
      final plate = tester.getRect(find.byType(CyberdeckMedia));
      final lines = _lines(tester);
      expect(lines, isNotEmpty);
      for (final line in lines) {
        expect(line.left, greaterThanOrEqualTo(plate.left));
        expect(line.right, lessThanOrEqualTo(plate.right));
        expect(line.top, greaterThanOrEqualTo(plate.top));
        expect(line.bottom, lessThanOrEqualTo(plate.bottom));
        expect(line.center.dx, closeTo(plate.center.dx, 1));
      }
    });
  }

  testWidgets('it says its own height where a parent asks', (tester) async {
    await tester.pumpWidget(
      const CyberdeckApp(
        home: Center(
          child: SizedBox(
            width: 156,
            child: IntrinsicHeight(
              child: CyberdeckMedia(semanticLabel: 'A map', aspectRatio: 2),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(CyberdeckMedia)).height, 78);
  });
}
