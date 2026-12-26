import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The two lamps behind every piece: one above and at the start of the line,
/// one below and at its end.
///
/// Give each the colour its light has a little away from the piece. Close to
/// the piece the light is almost white by itself, and where the two meet they
/// make white.
///
/// ```dart
/// BacklitApp(theme: BacklitThemeData.light(lamps: BacklitLamps.reef), home: const Today())
/// ```
///
/// {@category Theme}
@immutable
class BacklitLamps with Diagnosticable {
  /// Two lamps.
  const BacklitLamps({required this.upper, required this.lower});

  /// One colour for both.
  const BacklitLamps.single(Color color) : upper = color, lower = color;

  /// Warm above and cool below, as a window and a lamp together: the
  /// package's own.
  static const BacklitLamps daylight = BacklitLamps(
    upper: Color(0xFFFFB254),
    lower: Color(0xFF76ACFF),
  );

  /// Two warm ones.
  static const BacklitLamps ember = BacklitLamps(
    upper: Color(0xFFFFA03C),
    lower: Color(0xFFFF6E48),
  );

  /// Green and blue.
  static const BacklitLamps reef = BacklitLamps(
    upper: Color(0xFF3FDA98),
    lower: Color(0xFF3F9DFF),
  );

  /// Rose and violet.
  static const BacklitLamps dusk = BacklitLamps(
    upper: Color(0xFFFF8FA6),
    lower: Color(0xFF9A8BFF),
  );

  /// Yellow and lime.
  static const BacklitLamps citrus = BacklitLamps(
    upper: Color(0xFFFFD84D),
    lower: Color(0xFFA9DC52),
  );

  /// White, without a hue.
  static const BacklitLamps moon = BacklitLamps(
    upper: Color(0xFFE4EAF4),
    lower: Color(0xFFF4EADC),
  );

  /// Red: what is wrong, and an action that destroys something.
  static const BacklitLamps danger = BacklitLamps(
    upper: Color(0xFFFF4A3C),
    lower: Color(0xFFF2304E),
  );

  /// Green: what went well.
  static const BacklitLamps success = BacklitLamps(
    upper: Color(0xFF3FDA78),
    lower: Color(0xFF24C391),
  );

  /// The lamp above and at the start. What an opening is filled with is this
  /// one's light.
  final Color upper;

  /// The lamp below and at the end.
  final Color lower;

  /// The line of keyboard focus on a page of [brightness]: nearly white from
  /// the upper lamp in the dark look, the lower lamp's colour, deeper, in the
  /// light one, equally dark whatever its hue.
  Color focusLine(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return Color.lerp(upper, const Color(0xFFFFFFFF), 0.68)!;
    }
    final hue = HSLColor.fromColor(lower);
    var line = hue
        .withSaturation(math.min(hue.saturation, 0.46))
        .withLightness(math.min(hue.lightness, 0.58));
    // A green or a yellow is lighter to the eye than a blue of its lightness.
    while (line.toColor().computeLuminance() > 0.26) {
      line = line.withLightness(line.lightness - 0.02);
    }
    return line.toColor();
  }

  /// Between [a] and [b].
  static BacklitLamps lerp(BacklitLamps a, BacklitLamps b, double t) =>
      identical(a, b) || a == b
      ? a
      : BacklitLamps(
          upper: Color.lerp(a.upper, b.upper, t)!,
          lower: Color.lerp(a.lower, b.lower, t)!,
        );

  /// This with the lamps given changed.
  BacklitLamps copyWith({Color? upper, Color? lower}) =>
      BacklitLamps(upper: upper ?? this.upper, lower: lower ?? this.lower);

  @override
  bool operator ==(Object other) =>
      other is BacklitLamps && other.upper == upper && other.lower == lower;

  @override
  int get hashCode => Object.hash(upper, lower);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('upper', upper))
      ..add(ColorProperty('lower', lower));
  }
}
