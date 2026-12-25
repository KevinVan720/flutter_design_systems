import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';

final GlobalKey _shot = GlobalKey();

/// Loads what draws the light, for every test of the file.
void loadTheLight() {
  setUp(() async {
    // It loads outside the tests' clock.
    await TestWidgetsFlutterBinding.instance.runAsync(BacklitProgram.load);
  });
}

/// Shows [child] alone on a page.
Future<void> show(
  WidgetTester tester,
  Widget child, {
  BacklitThemeData? theme,
  double scale = 1,
  double width = 360,
  TextDirection direction = TextDirection.ltr,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    BacklitApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? BacklitThemeData.dark(),
      builder: (context, page) => MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: SingleChildScrollView(
        child: Center(
          child: RepaintBoundary(
            key: _shot,
            // Its light lies on the wall, so the wall is in the picture.
            child: BacklitWall(
              isBounded: false,
              child: SizedBox(
                width: width,
                child: Center(heightFactor: 1, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// The most colour of any pixel of what [show] shows, and how far to the
/// right the middle of its light is, from 0 to 1.
Future<({int most, double at})> colour(WidgetTester tester) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (width, data) = (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (width, bytes!);
  }))!;
  var most = 0;
  var sum = 0.0, moment = 0.0;
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    final r = data.getUint8(i);
    final g = data.getUint8(i + 1);
    final b = data.getUint8(i + 2);
    final top = r > g ? (r > b ? r : b) : (g > b ? g : b);
    final low = r < g ? (r < b ? r : b) : (g < b ? g : b);
    final chroma = top - low;
    if (chroma > most) most = chroma;
    // The wall has a little colour of its own.
    if (chroma < 12) continue;
    sum += chroma;
    moment += chroma * (i ~/ 4 % width);
  }
  return (most: most, at: sum == 0 ? 0.0 : moment / sum / width);
}

/// The pieces of [show]'s page with a lamp on, or with light in them.
Finder get lit => find.byWidgetPredicate(
  (w) =>
      w is BacklitSurface &&
      ((w.face.lamp?.power ?? 0) > 0 || w.face.level > 0),
);

/// Builds [parts] dark and light, with the light and without, from both
/// sides, at the usual and at twice the text size, on a wide and a narrow
/// place: none overflows and none throws.
void buildsEverywhere(Map<String, Widget Function()> parts) {
  for (final MapEntry(key: name, value: build) in parts.entries) {
    testWidgets('$name builds everywhere', (tester) async {
      for (final theme in [
        BacklitThemeData.dark(),
        BacklitThemeData.light(),
        BacklitThemeData.dark(effects: BacklitEffects.plain),
        BacklitThemeData.light(effects: BacklitEffects.plain),
      ]) {
        await show(tester, build(), theme: theme, settle: false);
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '$name at rest');
      }
      for (final direction in TextDirection.values) {
        for (final (scale, width) in const [(2.0, 360.0), (2.0, 280.0)]) {
          await show(
            tester,
            build(),
            scale: scale,
            width: width,
            direction: direction,
            settle: false,
          );
          await tester.pump(const Duration(milliseconds: 400));
          expect(
            tester.takeException(),
            isNull,
            reason: '$name, $direction, $scale in $width',
          );
        }
      }
    });
  }
}
