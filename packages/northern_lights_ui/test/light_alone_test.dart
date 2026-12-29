// Light that lies on something else, a picture or a style's line, adds to it and
// nothing more: where it ends it draws nothing, and leaves no hole in the page.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() {
  setUpAll(() => AuroraProgram.load());

  final parts = <String, Widget Function(int i)>{
    "on a style's line": (i) => AuroraButton.primary(
      onPressed: () {},
      style: const AuroraStyle(
        side: WidgetStatePropertyAll(
          BorderSide(color: Color(0xFF7A1FA2), width: 1.5),
        ),
      ),
      child: SizedBox(width: 24.0 + i % 40, height: 20),
    ),
    'on a picture': (i) => AuroraSurface(
      face: AuroraFace(
        fill: AuroraColors.dark.lit,
        hairline: 0,
        radius: 22,
        bare: true,
        flare: const AuroraFlare(),
      ),
      child: SizedBox(width: 56.0 + i % 40, height: 44),
    ),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('light $name leaves no hole where it ends', (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(1600, 1400);
      addTearDown(tester.view.reset);
      final shot = GlobalKey();
      await tester.pumpWidget(
        AuroraApp(
          debugShowCheckedModeBanner: false,
          theme: AuroraThemeData.dark(),
          darkTheme: AuroraThemeData.dark(),
          home: RepaintBoundary(
            key: shot,
            child: ColoredBox(
              color: AuroraColors.dark.ground,
              child: Wrap(
                children: [
                  // Ever steeper: somewhere next to nothing is left of it.
                  for (var i = 0; i < 120; i++)
                    AuroraTheme(
                      data: AuroraThemeData.dark(
                        effects: AuroraEffects(falloff: 1 + i / 4),
                      ),
                      child: part(i),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final box =
          shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final data = (await tester.runAsync(() async {
        final image = await box.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        image.dispose();
        return bytes!;
      }))!;
      var holes = 0;
      for (var i = 3; i < data.lengthInBytes; i += 4) {
        if (data.getUint8(i) < 255) holes++;
      }
      expect(holes, 0);
    });
  }
}
