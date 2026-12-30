// A part that turns from paper to ink under a press, or as it is chosen, can be read in
// every frame: its words turn when both colours read on what is drawn.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  final parts =
      <String, (Widget Function(ValueChanged<bool>, {bool on}), List<String>)>{
        'list row': (
          (press, {on = false}) => BrutalListTile(
            title: const Text('Route change'),
            subtitle: const Text('Line 4'),
            trailing: const Text('New'),
            selected: on,
            onTap: () => press(!on),
          ),
          ['Route change', 'Line 4', 'New'],
        ),
        'disclosure': (
          (press, {on = false}) => const BrutalDisclosure(
            title: Text('Delivery times'),
            subtitle: Text('By country'),
            child: Text('Two days'),
          ),
          ['Delivery times', 'By country'],
        ),
        'segment': (
          (press, {on = false}) => BrutalSegmentedButton<bool>(
            segments: const [
              BrutalSegment(value: false, label: Text('Week')),
              BrutalSegment(value: true, label: Text('Month')),
            ],
            value: on,
            onChanged: press,
          ),
          ['Month', 'Week'],
        ),
      };
  for (final MapEntry(key: name, value: (build, words)) in parts.entries) {
    testWidgets('a $name can be read as it turns', (tester) async {
      var on = false;
      await tester.pumpWidget(
        BrutalApp(
          brightness: Brightness.light,
          home: Center(
            child: StatefulBuilder(
              builder: (context, setState) =>
                  build((to) => setState(() => on = to), on: on),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final page = BrutalTheme.of(tester.element(find.text(words.first)))
          .colors
          .surface;

      // The frames in which a word can't be read.
      Future<void> read(String when) async {
        final low = <String, int>{};
        for (var frame = 0; frame < 24; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          for (final word in words) {
            final ink = tester
                .renderObject<RenderParagraph>(
                  find.descendant(
                    of: find.text(word),
                    matching: find.byType(RichText),
                    matchRoot: true,
                  ),
                )
                .text
                .style!
                .color!;
            // What is drawn under it: every fill there, from the page up.
            final middle = tester.getCenter(find.text(word));
            var ground = page;
            for (final surface in find.byType(BrutalSurface).evaluate()) {
              final box = surface.renderObject! as RenderBox;
              if ((box.localToGlobal(Offset.zero) & box.size).contains(
                middle,
              )) {
                ground = Color.alphaBlend(
                  (surface.widget as BrutalSurface).decoration.fill,
                  ground,
                );
              }
            }
            if (RawPalette.contrastRatio(ink, ground) < 2.8) {
              low.update(word, (n) => n + 1, ifAbsent: () => 1);
            }
          }
        }
        expect(low[words.first], isNull, reason: when);
        // The quieter words of a second line, for one at most.
        for (final word in words) {
          expect(low[word] ?? 0, lessThan(2), reason: '$word $when');
        }
      }

      final press = await tester.startGesture(
        tester.getCenter(find.text(words.first)),
      );
      await read('under the press');
      await press.up();
      await read('after it');
    });
  }
}
