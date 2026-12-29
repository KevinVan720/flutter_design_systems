// The knob of a slide to confirm stays in its round track.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final rtl in [false, true]) {
    testWidgets('held at the end, the knob stays in the round of the track, '
        '${rtl ? 'ar' : 'en'}', (tester) async {
      final shot = GlobalKey();
      await tester.pumpWidget(
        ExpressiveApp(
          locale: Locale(rtl ? 'ar' : 'en'),
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          home: Center(
            child: SizedBox(
              width: 360,
              child: RepaintBoundary(
                key: shot,
                child: ExpressiveSlideToConfirm(label: 'Pay', onConfirm: () {}),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final slide = find.byType(RawSlideToConfirm);
      final part = tester.getRect(slide);
      final extent = tester.widget<RawSlideToConfirm>(slide).thumbExtent;
      final rest = await _pixels(tester, shot);
      final hand = await tester.startGesture(
        part.centerLeft + Offset(rtl ? part.width - extent / 2 : extent / 2, 0),
      );
      await hand.moveBy(Offset((rtl ? -1 : 1) * (part.width - extent + 8), 0));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final held = await _pixels(tester, shot);
      // The middle of the round at the track's end, and the knob's own colour.
      final round = part.height / 2;
      final middle = Offset(rtl ? round : part.width - round, round);
      final knob = held(middle.dx - 16, middle.dy);
      expect(knob, isNot(rest(middle.dx - 16, middle.dy)));
      var near = 0;
      for (var y = .5; y < part.height; y++) {
        for (var x = .5; x < round; x++) {
          final at = Offset(rtl ? x : part.width - x, y);
          if ((at - middle).distance < round - 2) continue;
          if (held(at.dx, at.dy) == knob) near++;
        }
      }
      expect(
        near,
        0,
        reason: "pixels of the knob within 2 of the track's edge",
      );
      await hand.up();
      await tester.pumpAndSettle();
    });
  }
}

typedef _PixelAt = int Function(double x, double y);

// Reads what [shot] stands on, a pixel for each logical one.
Future<_PixelAt> _pixels(WidgetTester tester, GlobalKey shot) async {
  final boundary =
      shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (width, data) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return (image.width, data!);
  }))!;
  return (double x, double y) =>
      data.getUint32((y.floor() * width + x.floor()) * 4);
}
