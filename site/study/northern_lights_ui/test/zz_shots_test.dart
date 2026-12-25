import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_northern_lights/stint_northern_lights.dart';

void main() {
  final only = Platform.environment['ONLY'];
  for (final page in ['today', 'tasks', 'detail', 'comments', 'settings']) {
    for (final phone in [false, true]) {
      for (final light in [false, true]) {
        final name = 'stint_${page}_${phone ? 'phone' : 'desk'}_${light ? 'light' : 'dark'}';
        if (only != null && !RegExp(only).hasMatch(name)) continue;
        testWidgets(name, (tester) async {
          await tester.runAsync(auroraLoadFonts);
          await tester.runAsync(AuroraProgram.load);
          tester.view.physicalSize = phone ? const Size(804, 1748) : const Size(2880, 1960);
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final key = GlobalKey();
          final launch = StintLaunch.fromUri(Uri.parse('http://x/?page=$page&theme=${light ? 'light' : 'dark'}'));
          await tester.pumpWidget(RepaintBoundary(key: key, child: StintNorthernLights(launch: launch)));
          for (var i = 0; i < 30; i++) {
            await tester.pump(const Duration(milliseconds: 60));
          }
          await tester.runAsync(() async {
            final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await box.toImage(pixelRatio: 2);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File('${Platform.environment['OUT']}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
          });
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        }, variant: TargetPlatformVariant.only(phone ? TargetPlatform.iOS : TargetPlatform.macOS));
      }
    }
  }
}
