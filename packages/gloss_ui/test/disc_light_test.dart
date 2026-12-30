// The light on a disc with no body of its own, a calendar's day under the
// pointer, lies along the disc's crown. The band of light a button has was cut
// off by the edge of a disc nobody sees: a crooked sliver over the figure.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('it runs along the crown, ${direction.name}', (tester) async {
      const side = 36.0, dpr = 4.0;
      const ground = Color(0xFF2B3037);
      final key = GlobalKey();
      tester.view
        ..devicePixelRatio = dpr
        ..physicalSize = const Size.square(side * dpr);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: GlossTheme(
            data: GlossThemeData.jade(Brightness.dark),
            child: RepaintBoundary(
              key: key,
              child: const ColoredBox(
                color: ground,
                child: GlossSurface(
                  decoration: GlossSurfaceDecoration(
                    top: Color(0x00000000),
                    middle: Color(0x00000000),
                    bottom: Color(0x00000000),
                    foreground: Color(0xFFFFFFFF),
                    radius: side / 2,
                    focus: Color(0x73FFFFFF),
                  ),
                  child: SizedBox.square(dimension: side),
                ),
              ),
            ),
          ),
        ),
      );
      final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final pixels = (await tester.runAsync(() async {
        final image = await box.toImage(pixelRatio: dpr);
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        image.dispose();
        return bytes!;
      }))!;
      const across = side * dpr ~/ 1;
      var lit = 0;
      for (var y = 0; y < across ~/ 2; y++) {
        for (var x = 0; x < across; x++) {
          if (pixels.getUint8((y * across + x) * 4) < 0x2B + 24) continue;
          lit++;
          final from = math.sqrt(
            math.pow((x + .5) / dpr - side / 2, 2) +
                math.pow((y + .5) / dpr - side / 2, 2),
          );
          expect(from, greaterThan(side / 2 - 4.2), reason: '$x, $y');
        }
      }
      expect(lit, greaterThan(100));
    });
  }
}
