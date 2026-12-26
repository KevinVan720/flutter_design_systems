// The metal takes the palette's own colour, and the look's own without one.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/material/metal.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  for (final theme in [
    StreamlineThemeData.light(),
    StreamlineThemeData.dark(),
  ]) {
    final name = theme.colors.isLight ? 'day' : 'night';

    test('grey chrome has no tint, by $name', () {
      final m = Metal(
        theme.copyWith(
          colors: theme.colors.copyWith(chrome: const Color(0xFF8A8A8A)),
        ),
      );
      for (final finish in StreamlineFinish.values) {
        for (final c in m.chromeRamp(finish).$1) {
          expect((c.r, c.g), (c.g, c.b), reason: '$finish $c');
        }
      }
      for (final c in m.plateRamp(0).$1) {
        expect((c.r, c.g), (c.g, c.b), reason: 'plate $c');
      }
    });

    test('copper chrome is copper, as light and dark as before, by $name', () {
      const copper = Color(0xFFB87333);
      final own = Metal(theme);
      final m = Metal(
        theme.copyWith(colors: theme.colors.copyWith(chrome: copper)),
      );
      final before = own.chromeRamp().$1, after = m.chromeRamp().$1;
      for (final (i, c) in after.indexed) {
        expect(
          HSLColor.fromColor(c).lightness,
          closeTo(HSLColor.fromColor(before[i]).lightness, 0.01),
        );
        expect(c.r, greaterThanOrEqualTo(c.b));
      }
    });
  }

  test('a palette with chrome is another palette', () {
    const day = StreamlineColors.light();
    final copper = day.copyWith(chrome: const Color(0xFFB87333));
    expect(copper, isNot(day));
    expect(StreamlineColors.lerp(day, copper, 1), copper);
    expect(StreamlineColors.lerp(day, copper, 0), day);
  });
}
