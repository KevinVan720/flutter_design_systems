import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _shot = ValueKey('shot');

Future<ByteData> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!;
  }))!;
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('behind the latch the words are drawn in one ink, '
        '${direction.name}', (tester) async {
      tester.view.physicalSize = const Size(400, 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final theme = ApplianceThemeData.dark();
      await tester.pumpWidget(
        ApplianceTheme(
          data: theme,
          child: Directionality(
            textDirection: direction,
            child: Center(
              child: RepaintBoundary(
                key: _shot,
                child: SizedBox(
                  width: 320,
                  child: ApplianceSlideToConfirm(
                    label: 'Slide to pay',
                    // Between two pixels, where one ink shows round the other.
                    style: const ApplianceStyle(
                      textStyle: WidgetStatePropertyAll(
                        TextStyle(fontSize: 13.3),
                      ),
                    ),
                    onConfirm: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(ApplianceSlideToConfirm));
      final way = direction == TextDirection.ltr ? 1.0 : -1.0;
      final knob = Offset(
        direction == TextDirection.ltr ? box.left + 20 : box.right - 20,
        box.center.dy,
      );
      final hand = await tester.startGesture(knob);
      for (var i = 0; i < 8; i++) {
        await hand.moveBy(Offset(24 * way, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      final data = await _pixels(tester);
      final width = box.width.round();
      final fill = theme.colors.signal;
      final ink = theme.colors.onColor(fill);
      expect(ink.computeLuminance(), lessThan(fill.computeLuminance()));
      var dark = 0;
      for (var y = 10; y < box.height.round() - 10; y++) {
        for (var i = 20; i < 150; i++) {
          final x = direction == TextDirection.ltr ? i : width - 1 - i;
          final at = (y * width + x) * 4;
          final seen = Color.fromARGB(
            255,
            data.getUint8(at),
            data.getUint8(at + 1),
            data.getUint8(at + 2),
          );
          if (seen.computeLuminance() < fill.computeLuminance() * .5) dark++;
          // Between the fill and its ink, never the rail's light ink.
          expect(seen.b, lessThan(fill.b + .06), reason: 'at $x, $y');
        }
      }
      expect(dark, greaterThan(100), reason: 'the words are there');
      await hand.up();
      await tester.pumpAndSettle();
    });
  }
}
