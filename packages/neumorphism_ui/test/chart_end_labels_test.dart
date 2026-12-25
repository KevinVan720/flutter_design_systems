// The last date under a chart stands on one line where the others do: it moves in from the chart's side, and never past it
// or onto its neighbour.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/axis_labels.dart';

const _dates = [
  'Sep 7',
  'Sep 14',
  'Sep 21',
  'Sep 28',
  'Oct 5',
  'Oct 12',
  'Oct 19',
  'Oct 26',
  'Nov 2',
  'Nov 9',
  'Nov 16',
];

void main() {
  for (final rtl in [false, true]) {
    for (var width = 240.0; width <= 900; width += 22) {
      testWidgets('$width wide${rtl ? ', right to left' : ''}', (tester) async {
        const side = 14.0;
        await tester.pumpWidget(
          Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: width > 780 ? 780 : width,
                child: NeumorphicAxisLabels(
                  labels: _dates,
                  middle: (w, i) {
                    final x = side + (w - 2 * side) * i / (_dates.length - 1);
                    return rtl ? w - x : x;
                  },
                  slot: (w) => (w - 2 * side) / (_dates.length - 1),
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ),
          ),
        );
        final row = tester.getRect(find.byType(NeumorphicAxisLabels));
        final words = [
          for (final e in find.byType(RichText).evaluate())
            () {
              final render = e.renderObject! as RenderParagraph;
              final text = render.text.toPlainText();
              // Word by word: where the words break, the space between them hangs past its line, and nobody sees it.
              final boxes = [
                for (final word in RegExp(r'\S+').allMatches(text))
                  ...render.getBoxesForSelection(
                    TextSelection(
                      baseOffset: word.start,
                      extentOffset: word.end,
                    ),
                  ),
              ];
              final all = boxes
                  .map((b) => b.toRect())
                  .reduce((a, b) => a.expandToInclude(b));
              return (
                all.shift(render.localToGlobal(Offset.zero)),
                boxes.map((b) => b.top).toSet().length,
              );
            }(),
        ]..sort((a, b) => a.$1.left.compareTo(b.$1.left));
        expect(words.length, greaterThan(1));
        for (final (rect, _) in words) {
          expect(rect.left, greaterThanOrEqualTo(row.left - 0.5));
          expect(rect.right, lessThanOrEqualTo(row.right + 0.5));
        }
        for (var i = 1; i < words.length; i++) {
          expect(words[i].$1.left - words[i - 1].$1.right, greaterThan(4));
        }
        // An end label breaks only where a label between them does.
        final inner = [
          for (final (_, lines) in words.skip(1).take(words.length - 2)) lines,
        ];
        if (inner.isNotEmpty && inner.every((n) => n == 1)) {
          expect(words.first.$2, 1);
          expect(words.last.$2, 1);
        }
      });
    }
  }
}
