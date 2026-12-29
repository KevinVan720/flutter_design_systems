// A sheet's frame runs on past its foot and is cut there: where the sheet stands
// on a tab bar and not on the screen's edge, nothing of it lies on the bar.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  testWidgets('a sheet ends at its foot', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 600);
    addTearDown(tester.view.reset);
    final shot = GlobalKey();
    await tester.pumpWidget(
      StreamlineApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: shot,
          child: const ColoredBox(
            color: Color(0xFF00FF00),
            child: Column(
              children: [
                SizedBox(height: 200),
                StreamlineSheet(child: SizedBox(height: 200)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final foot = tester.getRect(find.byType(StreamlineSheet)).bottom;
    final box =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final data = (await tester.runAsync(() async {
      final image = await box.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return bytes!;
    }))!;
    var painted = 0;
    for (var y = foot.ceil(); y < 600; y++) {
      for (var x = 0; x < 402; x++) {
        final at = (y * 402 + x) * 4;
        if (data.getUint32(at) != 0x00FF00FF) painted++;
      }
    }
    expect(painted, 0);
  });
}
