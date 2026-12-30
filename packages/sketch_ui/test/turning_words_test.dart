// A step's number can be read in every frame as its circle fills: it changes colour when
// both colours read on what is drawn.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a step can be read as it is reached, ${brightness.name}', (
      tester,
    ) async {
      late StateSetter change;
      var step = 0;
      await tester.pumpWidget(
        SketchApp(
          brightness: brightness,
          home: StatefulBuilder(
            builder: (context, setState) {
              change = setState;
              return SketchStepProgress(
                steps: const [Text('Book'), Text('Pace'), Text('Reminders')],
                currentStep: step,
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final page = SketchTheme.of(tester.element(find.text('2')))
          .colors
          .surface;

      change(() => step = 1);
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        final ink = tester
            .renderObject<RenderParagraph>(find.text('2'))
            .text
            .style!
            .color!;
        final paint = tester.widget<CustomPaint>(
          find
              .ancestor(
                of: find.text('2'),
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is CustomPaint && w.painter is SketchDecorationPainter,
                ),
              )
              .first,
        );
        final fill =
            (paint.painter! as SketchDecorationPainter).decoration.fill;
        expect(
          RawPalette.contrastRatio(
            ink,
            fill == null ? page : Color.alphaBlend(fill, page),
          ),
          greaterThan(2.5),
          reason: 'frame $frame',
        );
      }
    });
  }
}
