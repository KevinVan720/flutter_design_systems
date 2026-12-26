// On a desktop a scroll view's bar reads on what it lies on, in light and dark.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the bar under a line of code, ${brightness.name}', (
      tester,
    ) async {
      late ComicThemeData theme;
      await tester.pumpWidget(
        ComicApp(
          brightness: brightness,
          home: Builder(
            builder: (context) {
              theme = ComicTheme.of(context);
              return Center(
                child: SizedBox(
                  width: 200,
                  child: ComicCodeBlock('flutter run --release ' * 6),
                ),
              );
            },
          ),
        ),
      );
      final bar = tester.widget<RawScrollbar>(
        find.descendant(
          of: find.byType(ComicCodeBlock),
          matching: find.byType(RawScrollbar),
        ),
      );
      expect(bar.thumbColor, theme.colors.darkModeLine);
    }, variant: TargetPlatformVariant.desktop());
  }
}
