// The line round a button that fills while it is held stays whole.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final rtl in [false, true]) {
    testWidgets('hold to confirm fills inside its line, ${rtl ? 'ar' : 'en'}', (
      tester,
    ) async {
      final shot = GlobalKey();
      await tester.pumpWidget(
        AntApp(
          locale: Locale(rtl ? 'ar' : 'en'),
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          home: Center(
            child: RepaintBoundary(
              key: shot,
              child: AntHoldToConfirm(
                label: 'Hold to delete',
                isDestructiveAction: true,
                onConfirm: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = find.byType(AntHoldToConfirm);
      final hold = await tester.startGesture(tester.getCenter(button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final pixelAt = await _pixels(tester, shot);
      final size = tester.getSize(button), middle = size.height / 2;
      int from(double x) => pixelAt(rtl ? size.width - x : x, middle);
      expect(
        from(6.5),
        isNot(from(size.width - 6.5)),
        reason: 'its start is filled, its end not yet',
      );
      expect(
        from(.5),
        from(size.width - .5),
        reason: 'the line at its filled start is the line at its end',
      );
      await hold.up();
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
  return (x, y) => data.getUint32((y.floor() * width + x.floor()) * 4);
}
