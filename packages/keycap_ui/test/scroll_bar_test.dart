// On a desktop a scroll view's bar reads on what it lies on, in light and dark.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the bar under a line of code, ${brightness.name}', (
      tester,
    ) async {
      late KeycapThemeData theme;
      await tester.pumpWidget(
        KeycapApp(
          brightness: brightness,
          home: Builder(
            builder: (context) {
              theme = KeycapTheme.of(context);
              return Center(
                child: SizedBox(
                  width: 200,
                  child: KeycapCodeBlock('flutter run --release ' * 6),
                ),
              );
            },
          ),
        ),
      );
      final bar = tester.widget<RawScrollbar>(
        find.descendant(
          of: find.byType(KeycapCodeBlock),
          matching: find.byType(RawScrollbar),
        ),
      );
      expect(bar.thumbColor, theme.colors.textMuted.withValues(alpha: .6));
    }, variant: TargetPlatformVariant.desktop());
  }
}
