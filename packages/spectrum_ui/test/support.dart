import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

final GlobalKey _shot = GlobalKey();

/// Shows [child] alone on a page.
Future<void> show(
  WidgetTester tester,
  Widget child, {
  SpectrumThemeData? theme,
  double scale = 1,
  double width = 360,
  TextDirection direction = TextDirection.ltr,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    SpectrumApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? SpectrumThemeData.light(),
      builder: (context, page) => MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: SingleChildScrollView(
        child: Center(
          child: RepaintBoundary(
            key: _shot,
            child: SizedBox(
              width: width,
              child: Center(heightFactor: 1, child: child),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// The colour of what [show] shows at [place], in the window's coordinates.
Future<Color> pixel(WidgetTester tester, Offset place) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final at = box.globalToLocal(place);
  return (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final i = (at.dy.floor() * image.width + at.dx.floor()) * 4;
    image.dispose();
    return Color.fromARGB(
      bytes!.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }))!;
}

/// Builds [parts] light and dark, from both sides, at the usual and at twice
/// the text size, on a wide and a narrow place: none overflows and none
/// throws.
void buildsEverywhere(Map<String, Widget Function()> parts) {
  for (final MapEntry(key: name, value: build) in parts.entries) {
    testWidgets('$name builds everywhere', (tester) async {
      for (final theme in [
        SpectrumThemeData.light(),
        SpectrumThemeData.dark(),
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

/// The most colour of any pixel of what [show] shows, and how far to the
/// right the middle of all of it is, from 0 to 1.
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
    sum += chroma;
    moment += chroma * (i ~/ 4 % width);
  }
  return (most: most, at: sum == 0 ? 0.0 : moment / sum / width);
}

/// How far to the right the middle of the lightest pixels of what [show] shows
/// is, from 0 to 1.
Future<double> lightestAt(WidgetTester tester) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final width = image.width;
    image.dispose();
    var many = 0, sum = 0;
    for (var i = 0; i < bytes.lengthInBytes; i += 4) {
      if (bytes.getUint8(i) < 200) continue;
      many++;
      sum += i ~/ 4 % width;
    }
    return many == 0 ? 0.0 : sum / many / width;
  }))!;
}
