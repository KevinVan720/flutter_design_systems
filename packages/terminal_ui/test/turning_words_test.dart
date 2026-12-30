// A row's words can be read in every frame of a press: they go to inverse video when the
// background's colour reads better on the bar as it comes.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

/// The colour drawn last behind [at] by what paints in [root].
Color _drawn(RenderObject root, Offset at, Color page) {
  final canvas = TestRecordingCanvas();
  root.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  var ground = page;
  for (final call in canvas.invocations) {
    final isUnder = switch (call.invocation.positionalArguments) {
      [final Rect box, Paint _] => box.contains(at),
      [final Path path, Paint _] => path.contains(at),
      _ => false,
    };
    if (!isUnder) continue;
    final paint = call.invocation.positionalArguments[1] as Paint;
    if (paint.style == PaintingStyle.fill) {
      ground = Color.alphaBlend(paint.color, ground);
    }
  }
  return ground;
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a row can be read through a press, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        TermApp(
          brightness: brightness,
          home: Align(
            alignment: Alignment.topLeft,
            child: TermListTile(
              title: const Text('Route change'),
              trailing: const Text('Read'),
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final row = tester.renderObject<RenderBox>(find.byType(TermListTile));
      final page = TermTheme.of(tester.element(find.text('Route change')))
          .background;

      // The frames in which a word can't be read.
      Future<void> read(String when) async {
        final low = <String, int>{};
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          for (final word in ['Route change', 'Read']) {
            final words = tester.renderObject<RenderParagraph>(find.text(word));
            final at = words.localToGlobal(
              words.size.center(Offset.zero),
              ancestor: row,
            );
            final reads = RawPalette.contrastRatio(
              words.text.style!.color!,
              _drawn(row, at, page),
            );
            if (reads < 2.8) low.update(word, (n) => n + 1, ifAbsent: () => 1);
          }
        }
        // The dim words at the end are fainter to begin with.
        expect(low['Route change'], isNull, reason: when);
        expect(low['Read'] ?? 0, lessThan(3), reason: when);
      }

      final press = await tester.startGesture(
        tester.getCenter(find.text('Route change')),
      );
      await read('under the press');
      await press.up();
      await read('after it');
    });

    testWidgets(
      'a date can be read as its field is pressed, ${brightness.name}',
      (tester) async {
        await tester.pumpWidget(
          TermApp(
            brightness: brightness,
            home: Align(
              alignment: Alignment.topLeft,
              child: TermDatePicker(
                value: DateTime(2026, 11, 12),
                firstDate: DateTime(2026),
                lastDate: DateTime(2027),
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final date = find.text('2026-11-12');
        final field = tester.renderObject<RenderBox>(
          find.byType(TermDatePicker),
        );
        final page = TermTheme.of(tester.element(date)).background;
        final press = await tester.startGesture(tester.getCenter(date));
        var low = 0;
        for (var frame = 0; frame < 30; frame++) {
          if (frame == 15) await press.up();
          await tester.pump(const Duration(milliseconds: 16));
          final words = tester.renderObject<RenderParagraph>(date);
          final at = words.localToGlobal(
            words.size.center(Offset.zero),
            ancestor: field,
          );
          final reads = RawPalette.contrastRatio(
            words.text.style!.color!,
            _drawn(field, at, page),
          );
          if (reads < 2) low++;
        }
        expect(low, 0);
      },
    );
  }
}
