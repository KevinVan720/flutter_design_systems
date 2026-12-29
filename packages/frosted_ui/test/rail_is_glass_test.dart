// The rail is a bar of glass, as the sidebar is: what lies behind it is
// blurred, so its words don't stand on a sharp picture. It had the glass's
// tint alone.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

class _Stripes extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    for (var y = 0.0; y < size.height; y += 8) {
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, 4),
        Paint()..color = const Color(0xFF000000),
      );
      canvas.drawRect(
        Rect.fromLTWH(0, y + 4, size.width, 4),
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => false;
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('stripes behind it are blurred, ${brightness.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(200, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        FrostedTheme(
          data: FrostedThemeData.opal(brightness),
          child: MediaQuery(
            data: const MediaQueryData(size: Size(200, 400)),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: RepaintBoundary(
                key: key,
                child: CustomPaint(
                  painter: _Stripes(),
                  child: Row(
                    children: [
                      FrostedNavigationRail(
                        items: const [
                          FrostedNavItem(
                            Icon(FrostedGlyphs.house),
                            Text('Home'),
                          ),
                        ],
                        selectedIndex: 0,
                        onDestinationSelected: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = (await tester.runAsync(() async {
        final image = await box.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return data!.buffer.asUint8List();
      }))!;
      int spread(int x) {
        final column = [
          for (var y = 200; y < 300; y++) bytes[(y * 200 + x) * 4],
        ];
        column.sort();
        return column.last - column.first;
      }

      expect(spread(150), 255, reason: 'beside it the stripes are sharp');
      expect(spread(40), lessThan(6), reason: 'under it they are one grey');
    });
  }
}
