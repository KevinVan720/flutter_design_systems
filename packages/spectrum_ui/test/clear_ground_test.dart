// A shadow falls round a piece, never inside it: one with a clear ground is as
// even with a shadow as without.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

void main() {
  for (final theme in [SpectrumThemeData.light(), SpectrumThemeData.dark()]) {
    testWidgets('a clear piece, ${theme.colors.isDark ? 'dark' : 'light'}', (
      tester,
    ) async {
      Future<Color> middle({required bool shadow}) async {
        await show(
          tester,
          SpectrumSurface(
            face: SpectrumFace(
              fill: const Color(0x33FFFFFF),
              radius: 8,
              elevation: shadow
                  ? SpectrumElevation.elevated
                  : SpectrumElevation.none,
            ),
            child: const SizedBox(width: 120, height: 60),
          ),
          theme: theme,
        );
        final box = tester.getRect(find.byType(SpectrumSurface));
        return pixel(tester, box.bottomCenter - const Offset(0, 6));
      }

      expect(await middle(shadow: true), await middle(shadow: false));
    });
  }
}
