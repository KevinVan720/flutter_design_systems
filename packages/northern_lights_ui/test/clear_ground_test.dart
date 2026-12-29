// A shadow falls round a piece, never inside it: one with a clear ground is as
// even with a shadow as without.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

import 'support.dart';

void main() {
  double shade(Color color) => (color.r + color.g + color.b) / 3;

  for (final theme in [AuroraThemeData.light(), AuroraThemeData.dark()]) {
    testWidgets('a clear piece, ${theme.colors.isDark ? 'dark' : 'light'}', (
      tester,
    ) async {
      Future<Color> middle({required bool shadow}) async {
        await show(
          tester,
          AuroraSurface(
            face: AuroraFace(
              fill: const Color(0x33FFFFFF),
              radius: 8,
              lift: shadow ? 24 : 0,
            ),
            child: const SizedBox(width: 120, height: 60),
          ),
          theme: theme,
        );
        final box = tester.getRect(find.byType(AuroraSurface));
        return pixel(tester, box.bottomCenter - const Offset(0, 6));
      }

      expect(await middle(shadow: true), await middle(shadow: false));
    });
  }

  testWidgets('no shadow of Cancel on the choices over it', (tester) async {
    await show(
      tester,
      Padding(
        padding: const EdgeInsets.all(24),
        child: AuroraActionSheet(
          actions: [
            AuroraSheetAction('Pin', onPressed: () {}),
            AuroraSheetAction('Unpin', onPressed: () {}),
          ],
          onCancel: () {},
        ),
      ),
      theme: AuroraThemeData.light(),
    );
    final first = tester.getRect(find.text('Pin'));
    final last = tester.getRect(find.text('Unpin'));
    final side = last.left - 60;
    expect(
      shade(await pixel(tester, Offset(side, last.bottom + 6))),
      moreOrLessEquals(
        shade(await pixel(tester, Offset(side, first.center.dy))),
        epsilon: 0.004,
      ),
    );
  });
}
