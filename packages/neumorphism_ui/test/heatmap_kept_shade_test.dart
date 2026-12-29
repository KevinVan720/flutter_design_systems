// A heatmap's cells take their lights and shades from pictures kept with it, so that a page scrolled with one blurs
// nothing anew.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/frames.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/inner_shade.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/kept_shades.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets("a heatmap's cells blur nothing anew (${brightness.name})", (
      tester,
    ) async {
      final there = _pictures();
      await tester.pumpWidget(
        NeumorphicApp(
          brightness: brightness,
          home: const Center(
            child: SizedBox(
              width: 360,
              child: NeumorphicHeatmap(
                semanticLabel: 'Glasses by hour',
                rowLabels: ['Mon', 'Tue'],
                columnLabels: ['8 AM', '12 PM', '4 PM'],
                values: [
                  [1, 3, 2],
                  [0, 4, null],
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final blurred = <Symbol>[];
      var pictures = 0;
      for (final paint
          in find
              .descendant(
                of: find.byType(NeumorphicHeatmap),
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is CustomPaint &&
                      '${w.painter.runtimeType}'.contains(
                        RegExp('Heatmap|Ramp'),
                      ),
                ),
              )
              .evaluate()) {
        expect(
          paint.renderObject,
          paints..everything((method, arguments) {
            if (arguments.whereType<Paint>().any((p) => p.maskFilter != null)) {
              blurred.add(method);
            }
            if (method == #drawImageRect) pictures++;
            return true;
          }),
        );
      }
      expect(blurred, isEmpty);
      // Two in each of five dimples and in the key's five; two round each chip, and the least value has none.
      expect(pictures, 20 + 16);
      final held = there.length;
      expect(held, lessThanOrEqualTo(20));
      await tester.pumpWidget(const SizedBox());
      expect(there, isEmpty, reason: 'they go with the heatmap');
    });

    testWidgets('a kept shade is the one drawn live (${brightness.name})', (
      tester,
    ) async {
      final c = NeumorphicThemeData.porcelain(brightness).colors;
      Future<Uint8List> cell(NeumorphicKeptShades? kept) async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..scale(3)
          ..drawColor(c.background, BlendMode.srcOver);
        for (final at in const [Offset(8, 8), Offset(42.3, 8.7)]) {
          final box = at & const Size(26, 22);
          neumorphicPaintPressed(
            canvas,
            neumorphicRound(RRect.fromRectXY(box, 5.5, 5.5)),
            c,
            light: (const Offset(-1, -1), 2),
            dark: (const Offset(1, 1), 2),
            kept: kept,
          );
          neumorphicPaintRaised(
            canvas,
            neumorphicRound(RRect.fromRectXY(box.deflate(6), 2.5, 2.5)),
            c,
            light: (const Offset(-1.5, -1.5), 3),
            dark: (const Offset(2, 2), 4),
            kept: kept,
          );
        }
        final recorded = recorder.endRecording();
        final image = recorded.toImageSync(240, 120);
        recorded.dispose();
        final data = await tester.runAsync(image.toByteData);
        image.dispose();
        return data!.buffer.asUint8List();
      }

      final shades = NeumorphicKeptShades();
      addTearDown(shades.dispose);
      final live = await cell(null), kept = await cell(shades);
      var worst = 0;
      for (var i = 0; i < live.length; i++) {
        worst = math.max(worst, (live[i] - kept[i]).abs());
      }
      // The tests' own renderer softens a box at two sizes in two ways, up to ten levels apart; on a phone it is two.
      expect(worst, lessThanOrEqualTo(10));
    });
  }
}

/// The pictures there are, from now on.
Set<ui.Image> _pictures() {
  final there = <ui.Image>{};
  void hear(ObjectEvent event) {
    if (event.object case final ui.Image image) {
      event is ObjectCreated ? there.add(image) : there.remove(image);
    }
  }

  FlutterMemoryAllocations.instance.addListener(hear);
  addTearDown(() => FlutterMemoryAllocations.instance.removeListener(hear));
  return there;
}
