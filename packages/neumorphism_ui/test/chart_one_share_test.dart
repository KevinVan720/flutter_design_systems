// A pie chart of one share shows that share, all the way round.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

const _one = [NeumorphicPieSlice('Kitchen', 12)];
const _two = [NeumorphicPieSlice('Kitchen', 12), NeumorphicPieSlice('Bath', 1)];

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('one share is a whole ring, ${brightness.name}', (
      tester,
    ) async {
      const page = ValueKey('page');
      Future<List<int>> ring(List<NeumorphicPieSlice> slices) async {
        await tester.pumpWidget(
          NeumorphicApp(
            theme: NeumorphicThemeData.light(),
            darkTheme: NeumorphicThemeData.dark(),
            brightness: brightness,
            home: RepaintBoundary(
              key: page,
              child: Center(
                child: SizedBox(
                  width: 320,
                  child: NeumorphicPieChart(
                    semanticLabel: 'Projects',
                    slices: slices,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final donut = tester.getRect(
          find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.painter.runtimeType.toString() == '_DonutPainter',
          ),
        );
        final radius = donut.shortestSide * (1 - .15) / 2 - 4;
        final box = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(page),
        );
        return (await tester.runAsync(() async {
          final image = await box.toImage();
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          ))!;
          final width = image.width;
          image.dispose();
          // Halfway in the ring, at its right, its bottom and between them.
          return [
            for (final turn in [0.0, .8, 1.5])
              () {
                final at = donut.center + Offset.fromDirection(turn, radius);
                return data.getUint32(
                  (at.dy.floor() * width + at.dx.floor()) * 4,
                );
              }(),
          ];
        }))!;
      }

      expect(await ring(_one), await ring(_two));
    });
  }
}
