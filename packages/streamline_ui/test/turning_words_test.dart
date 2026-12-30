// A day's figure can be read in every frame as its key comes: it changes colour when both
// colours read on what is drawn.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a day can be read as it is chosen, ${brightness.name}', (
      tester,
    ) async {
      late StateSetter change;
      var chosen = DateTime(2026, 11, 12);
      await tester.pumpWidget(
        StreamlineApp(
          brightness: brightness,
          home: StatefulBuilder(
            builder: (context, setState) {
              change = setState;
              return StreamlineCalendar(
                firstDate: DateTime(2026),
                lastDate: DateTime(2026, 12, 31),
                currentDate: DateTime(2026, 11, 2),
                selectedDate: chosen,
                onDateChanged: (_) {},
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final colors = StreamlineTheme.of(tester.element(find.text('17'))).colors;
      Color figure() => tester
          .renderObject<RenderParagraph>(find.text('17'))
          .text
          .style!
          .color!;
      final rest = figure();

      change(() => chosen = DateTime(2026, 11, 17));
      final seen = <Color>[];
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(figure());
      }
      // One colour or the other, nothing between them: on a key that has come
      // half way a colour half way is the key's own.
      expect(seen.toSet(), {rest, colors.onAccent});
      expect(seen.last, colors.onAccent);
      // It takes the new one where it reads better on the key as it is by then.
      expect(seen.indexOf(colors.onAccent), inInclusiveRange(1, 6));
    });
  }
}
