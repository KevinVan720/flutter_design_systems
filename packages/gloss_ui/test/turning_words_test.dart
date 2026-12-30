// A day can be read in every frame as it is chosen: its figure changes colour at the
// moment both colours read on what is drawn.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a day can be read as it is chosen, ${brightness.name}', (
      tester,
    ) async {
      var chosen = DateTime(2026, 11, 12);
      await tester.pumpWidget(
        GlossApp(
          brightness: brightness,
          home: StatefulBuilder(
            builder: (context, setState) => GlossCalendar(
              firstDate: DateTime(2026),
              lastDate: DateTime(2026, 12, 31),
              currentDate: DateTime(2026, 11, 12),
              selectedDate: chosen,
              onDateChanged: (date) => setState(() => chosen = date),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final page = GlossTheme.of(tester.element(find.byType(GlossCalendar)))
          .colors
          .page;
      Color figure(String day) => tester
          .renderObject<RenderParagraph>(find.text(day))
          .text
          .style!
          .color!;
      Color drawn(String day) => Color.alphaBlend(
        tester
            .widget<GlossSurface>(
              find
                  .ancestor(
                    of: find.text(day),
                    matching: find.byType(GlossSurface),
                  )
                  .first,
            )
            .decoration
            .middle,
        page,
      );

      await tester.tap(find.text('17'));
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        for (final day in ['12', '17']) {
          expect(
            RawPalette.contrastRatio(figure(day), drawn(day)),
            greaterThan(2.8),
            reason: '$day, frame $frame',
          );
        }
      }
      expect(chosen.day, 17);
    });
  }
}
