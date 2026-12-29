// A shadow falls round a piece, never inside it: one with a clear ground is as
// even with a shadow as without.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

import 'support.dart';

void main() {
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
}
