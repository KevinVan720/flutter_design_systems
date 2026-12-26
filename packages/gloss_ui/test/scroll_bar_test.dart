// On a desktop a scroll view's bar reads on what it lies on, in light and dark.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the bar under a line of code, ${brightness.name}', (
      tester,
    ) async {
      late GlossThemeData theme;
      await tester.pumpWidget(
        GlossApp(
          brightness: brightness,
          home: Builder(
            builder: (context) {
              theme = GlossTheme.of(context);
              return Center(
                child: SizedBox(
                  width: 200,
                  child: GlossCodeBlock('flutter run --release ' * 6),
                ),
              );
            },
          ),
        ),
      );
      final bar = tester.widget<RawScrollbar>(
        find.descendant(
          of: find.byType(GlossCodeBlock),
          matching: find.byType(RawScrollbar),
        ),
      );
      expect(bar.thumbColor, theme.colors.textSecondary.withValues(alpha: .6));
    }, variant: TargetPlatformVariant.desktop());
  }
}
