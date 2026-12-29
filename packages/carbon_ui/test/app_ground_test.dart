// The app paints its background behind whatever it shows. Where the device asks for less
// motion a page comes without its sheet, and on a page of the app's own the words
// of dark mode stood on the browser's white.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

void main() {
  for (final (brightness, still) in [
    for (final brightness in Brightness.values) ...[
      (brightness, false),
      (brightness, true),
    ],
  ]) {
    testWidgets('an empty page, ${brightness.name}'
        '${still ? ', with less motion' : ''}', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: still);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final shot = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: shot,
          child: CarbonApp(
            brightness: brightness,
            debugShowCheckedModeBanner: false,
            home: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boundary =
          shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final (width, height, data) = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData();
        final size = (image.width, image.height);
        image.dispose();
        return (size.$1, size.$2, data!);
      }))!;
      // As a picture keeps a colour: red, green, blue, alpha.
      final argb = CarbonThemeData.of(brightness).colors.background.toARGB32();
      final ground = (argb & 0xFFFFFF) << 8 | argb >> 24;
      for (final (x, y) in [
        (0, 0),
        (width ~/ 2, height ~/ 2),
        (width - 1, height - 1),
      ]) {
        expect(data.getUint32((y * width + x) * 4), ground, reason: '$x, $y');
      }
    });
  }
}
