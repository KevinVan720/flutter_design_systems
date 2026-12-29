// A light neutral of an app's own, between the clay and the background or a
// hair beside them, casts the neutral's shade: a trace of lilac so near white
// was taken for a hue and made a violet. A tint keeps the shade of its own hue.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

double _hue(Color color) => HSLColor.fromColor(color).hue;

double _richness(Color color) => HSLColor.fromColor(color).saturation;

void _expectNear(Color got, Color want) {
  for (final (a, b) in [(got.r, want.r), (got.g, want.g), (got.b, want.b)]) {
    expect(a, moreOrLessEquals(b, epsilon: .01), reason: '$got, $want');
  }
}

void main() {
  for (final palette in clayPalettes) {
    final c = palette.day;

    test('${palette.id}: a neutral between two takes what lies between', () {
      for (final t in [.1, .25, .5, .75, .9]) {
        _expectNear(
          c.shadeOf(Color.lerp(c.clay, c.background, t)!),
          Color.lerp(c.clayShade, c.backgroundShade, t)!,
        );
        _expectNear(
          c.shadeOf(Color.lerp(c.background, c.well, t)!),
          c.backgroundShade,
        );
      }
    });

    test('${palette.id}: the three neutrals and the tints keep theirs', () {
      expect(c.shadeOf(c.clay), c.clayShade);
      expect(c.shadeOf(c.background), c.backgroundShade);
      expect(c.shadeOf(c.well), c.backgroundShade);
      for (final tint in ClayTint.values) {
        final fill = c.tint(tint), shade = c.shadeOf(fill);
        expect(_hue(shade), moreOrLessEquals(_hue(fill), epsilon: 1));
        expect(
          _richness(shade),
          moreOrLessEquals(
            (_richness(fill) * .9 + .18).clamp(0, 1),
            epsilon: .02,
          ),
          reason: '$tint',
        );
      }
    });
  }

  test("a neutral a hair beside Clay's own is no violet", () {
    const c = ClayColors.light();
    final shade = c.shadeOf(const Color(0xFFF5F4FA));
    expect(_richness(shade), lessThan(_richness(c.clayShade) + .02));
  });
}
