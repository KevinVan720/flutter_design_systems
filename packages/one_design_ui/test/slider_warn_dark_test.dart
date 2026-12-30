import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

// The part of a slider that is more than is good was the same pale pink in light and dark mode: in the dark the brightest
// thing on the bar.
void main() {
  for (final brightness in Brightness.values) {
    testWidgets('what is too much stays quiet (${brightness.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        OneApp(
          brightness: brightness,
          home: Center(
            child: SizedBox(
              width: 300,
              child: OneSlider(
                value: 0.2,
                warnFrom: 0.8,
                semanticLabel: 'Volume',
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final colors = OneTheme.of(tester.element(find.byType(OneSlider))).colors;
      final warn = tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byType(OneSlider),
              matching: find.descendant(
                of: find.byType(FractionallySizedBox),
                matching: find.byType(ColoredBox),
              ),
            ),
          )
          .color;
      double apart(Color a, Color b) {
        final (la, lb) = (a.computeLuminance(), b.computeLuminance());
        return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
      }

      // It stands off the bar, and much less than the knob does.
      expect(apart(warn, colors.track), inInclusiveRange(1.1, 2.0));
      expect(apart(warn, colors.knob), greaterThan(1.4));
    });
  }
}
