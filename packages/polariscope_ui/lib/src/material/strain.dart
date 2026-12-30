// The colour of the look's plastic under strain, for what is painted without the plastic itself: a sound's bars, words
// on their way in.
import 'dart:math' as math;
import 'dart:ui';

import '../theme/theme.dart';
import 'lut.dart';

/// The colour of [theme]'s plastic at [retardation] nanometres. When the theme
/// has no bands, it is the colour of main buttons.
Color strainColor(PolariscopeThemeData theme, double retardation) {
  final c = theme.colors;
  final strength = theme.effects.bands.strength.clamp(0.0, 1.0);
  if (strength == 0) return c.key;
  var (r, g, b) = MichelLevyTable.instance.darkField(retardation);
  if (c.brightness == Brightness.light) (r, g, b) = (1 - r, 1 - g, 1 - b);
  double seen(double v) => math.pow(v.clamp(0.0, 1.0), 1 / 2.2).toDouble();
  final band = Color.from(
    alpha: 1,
    red: seen(r),
    green: seen(g),
    blue: seen(b),
  );
  return Color.lerp(c.key, band, .72 * strength)!;
}
