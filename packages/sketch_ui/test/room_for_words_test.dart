import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

/// A segment's words keep clear of its lines, and a gauge's label is whole.
void main() {
  setUpAll(sketchLoadFonts);
  Future<void> show(WidgetTester t, Widget child, {double scale = 1}) async {
    await t.pumpWidget(
      SketchApp(
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: Center(child: child),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  for (final chosen in const [0, 1]) {
    testWidgets('segment $chosen chosen: the words stand clear of the lines', (
      t,
    ) async {
      await show(
        t,
        UnconstrainedBox(
          child: SketchSegmentedButton<int>(
            segments: const [
              SketchSegment(value: 0, label: 'List'),
              SketchSegment(value: 1, label: 'Table'),
            ],
            selected: {chosen},
            onSelectionChanged: (_) {},
          ),
        ),
      );
      final row = t.getRect(find.byType(SketchSegmentedButton<int>));
      final first = t.getRect(find.text('List'));
      final last = t.getRect(find.text('Table'));
      expect(first.left - row.left, greaterThanOrEqualTo(10));
      expect(row.right - last.right, greaterThanOrEqualTo(10));
      expect(last.left - first.right, greaterThanOrEqualTo(20));
    });
  }

  for (final scale in const [1.0, 2.0]) {
    testWidgets('the reading keeps its size and place, text $scale', (t) async {
      final places = <Rect>[];
      for (final label in const ['Goal', 'Week total']) {
        await show(t, SketchGauge(value: .62, label: label), scale: scale);
        places.add(
          t
              .getRect(find.text('62%'))
              .shift(-t.getTopLeft(find.byType(SketchGauge))),
        );
      }
      expect(places.last, rectMoreOrLessEquals(places.first, epsilon: .5));
    });
  }

  for (final size in const [110.0, 160.0, 220.0]) {
    for (final scale in const [1.0, 2.0]) {
      for (final label in const ['Week total', 'Hours tracked this week']) {
        testWidgets(
          '"$label" is whole in a gauge of ${size.round()}, text $scale',
          (t) async {
            await show(
              t,
              SketchGauge(value: .62, label: label, size: size),
              scale: scale,
            );
            final words = t.renderObject<RenderParagraph>(find.text(label));
            expect(words.didExceedMaxLines, isFalse);
            expect(
              words.getMinIntrinsicWidth(double.infinity),
              lessThanOrEqualTo(words.size.width + .5),
            );
          },
        );
      }
    }
  }
}
