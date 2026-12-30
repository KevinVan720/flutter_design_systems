import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

/// The open tab and its panel have one edge: where the tab stands at the
/// panel's start, its side goes on into the panel's.
void main() {
  for (final (name, theme) in [
    ('light', RetroDesktopThemeData.classic()),
    ('dark', RetroDesktopThemeData.classic(Brightness.dark)),
    (
      'Chisel',
      RetroDesktopThemeData.classic().copyWith(
        appearance: RetroDesktopAppearance.chisel,
      ),
    ),
  ]) {
    for (final direction in TextDirection.values) {
      for (final ratio in [1.0, 2.0]) {
        testWidgets('the first tab and its panel have one side: $name, '
            '${direction.name}, at ${ratio.round()}x', (tester) async {
          tester.view.devicePixelRatio = ratio;
          tester.view.physicalSize = const Size(400, 300) * ratio;
          addTearDown(tester.view.reset);
          final shot = GlobalKey();
          await tester.pumpWidget(
            RetroDesktopApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: Directionality(
                textDirection: direction,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: RepaintBoundary(
                    key: shot,
                    child: SizedBox(
                      width: 300,
                      child: RetroDesktopTabBar(
                        tabs: const [Text('Overview'), Text('Activity')],
                        selectedIndex: 0,
                        onChanged: (_) {},
                        child: const SizedBox(height: 40),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final box =
              shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final (width, high, dots) = (await tester.runAsync(() async {
            final image = await box.toImage(pixelRatio: ratio);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            );
            final size = (image.width, image.height, bytes!);
            image.dispose();
            return size;
          }))!;
          int at(int x, int y) =>
              dots.getUint32(((y * width) + x) * 4) & 0xFFFFFF00;
          // The side's outermost line, from the tab's words down to the
          // panel's.
          final x = direction == TextDirection.ltr ? 0 : width - 1;
          final from = (16 * ratio).round(), to = high - (8 * ratio).round();
          expect(
            {for (var y = from; y < to; y++) at(x, y)},
            hasLength(1),
            reason: 'the side is broken',
          );
        });
      }
    }
  }
}
