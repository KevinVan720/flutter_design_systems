// A plate of clear plastic is clear in its middle: the colours it was cast with
// come in at the gate, run along its walls and leave one late weld line, and
// between them nothing is drawn. Measured off the pixels, in dark mode, where
// clear plastic is as dark as the page.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

void main() {
  testWidgets('a plate keeps its clear middle', (tester) async {
    expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
    tester.view
      ..physicalSize = const Size(1100, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final shot = GlobalKey();
    await tester.pumpWidget(
      PolariscopeApp(
        brightness: Brightness.dark,
        home: RepaintBoundary(
          key: shot,
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              for (var i = 0; i < 8; i++)
                const PolariscopeCard(child: SizedBox(width: 480, height: 160)),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final box =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final data = (await tester.runAsync(() async {
      final image = await box.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return bytes!;
    }))!;
    final width = box.size.width.round();
    var clear = 0, all = 0;
    for (var i = 0; i < 8; i++) {
      final r = tester.getRect(find.byType(PolariscopeCard).at(i)).deflate(24);
      for (var y = r.top.ceil(); y < r.bottom; y++) {
        for (var x = r.left.ceil(); x < r.right; x++) {
          final at = (y * width + x) * 4;
          all++;
          if (data.getUint8(at) < 40 &&
              data.getUint8(at + 1) < 40 &&
              data.getUint8(at + 2) < 40) {
            clear++;
          }
        }
      }
    }
    // About half of the eight plates. A term that never fades fills a quarter
    // more of them with colour.
    expect(clear / all, greaterThan(0.36));
  });
}
