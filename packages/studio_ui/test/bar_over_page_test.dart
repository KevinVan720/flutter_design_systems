// The line under a page's bar falls on what scrolls there.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a bar\'s lower line over what scrolls, ${brightness.name}', (
      tester,
    ) async {
      const red = Color(0xFFFF0000);
      final page = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: page,
          child: StudioApp(
            brightness: brightness,
            home: const StudioScreen(
              topBar: StudioAppBar(title: Text('Library')),
              fullBleed: true,
              body: SizedBox(height: 2000, child: ColoredBox(color: red)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final foot = tester.getRect(find.byType(StudioAppBar)).bottom.round();
      final pixels = await tester.runAsync(() async {
        final image =
            await (page.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        Color at(int x, int y) {
          final i = (y * image.width + x) * 4;
          return Color.fromARGB(
            data!.getUint8(i + 3),
            data.getUint8(i),
            data.getUint8(i + 1),
            data.getUint8(i + 2),
          );
        }

        final seen = (at(400, foot), at(400, foot + 40));
        image.dispose();
        return seen;
      });
      expect(pixels!.$2, red);
      expect(pixels.$1, isNot(red), reason: 'the line under the bar');
    });
  }
}
