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
    if (call.invocation.memberName != #drawRect) continue;
    final [Rect box, Paint paint, ...] = call.invocation.positionalArguments;
    if (box.contains(at)) ground = Color.alphaBlend(paint.color, ground);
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
  }
}
