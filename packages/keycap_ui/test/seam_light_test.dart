// The thin light in the seam round a key's foot is one a phone draws quickly.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets('the light in the seam is not too fine', (tester) async {
    final theme = KeycapThemeData.dark();
    final colors = theme.colors;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: KeycapTheme(
          data: theme,
          child: Center(
            child: SizedBox(
              width: 120,
              height: 48,
              child: KeycapCap(
                decoration: KeycapCapDecoration.of(colors.alpha, colors)
                    .copyWith(
                      backlight: KeycapBacklight.accent.lightIn(colors),
                      glow: KeycapGlow.seam,
                    ),
                walls: theme.profile.walls(48),
              ),
            ),
          ),
        ),
      ),
    );
    expect(
      await tester.runDesignCheck(const DesignBlurCheck(label: 'Keycap')),
      hasNoDesignProblems,
    );
  });
}
