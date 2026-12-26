// On a desktop a scroll view's bar reads on what it lies on, in light and dark.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the bar under a line of code, ${brightness.name}', (
      tester,
    ) async {
      late StudioThemeData theme;
      await tester.pumpWidget(
        StudioApp(
          brightness: brightness,
          home: Builder(
            builder: (context) {
              theme = StudioTheme.of(context);
              return Center(
                child: SizedBox(
                  width: 200,
                  child: StudioCodeBlock('flutter run --release ' * 6),
                ),
              );
            },
          ),
        ),
      );
      final bar = tester.widget<RawScrollbar>(
        find.descendant(
          of: find.byType(StudioCodeBlock),
          matching: find.byType(RawScrollbar),
        ),
      );
      expect(bar.thumbColor, theme.colors.onDisplayMuted);
    }, variant: TargetPlatformVariant.desktop());
  }
}
