import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A colour for the plastic, which stays transparent.
///
/// It shows on main buttons, selections, switches that are on, the focus, links
/// and the first series of a chart. Everything else stays clear, and errors
/// stay red.
///
/// Take [amber], [blue] or any colour of your own:
///
/// ```dart
/// PolariscopeThemeData.light(dye: PolariscopeDye.amber)
/// PolariscopeThemeData.dark(dye: const PolariscopeDye(Color(0xFF2FB38A)))
/// ```
///
/// {@category Theme}
@immutable
class PolariscopeDye with Diagnosticable {
  /// Plastic in [color].
  const PolariscopeDye(Color this.color);

  const PolariscopeDye._clear() : color = null;

  /// Clear plastic, which is Polariscope's own.
  static const PolariscopeDye clear = PolariscopeDye._clear();

  /// Amber.
  static const PolariscopeDye amber = PolariscopeDye(Color(0xFFFFA826));

  /// Blue.
  static const PolariscopeDye blue = PolariscopeDye(Color(0xFF3D8BFF));

  /// The colour; null for [clear].
  final Color? color;

  /// Whether the plastic is clear.
  bool get isClear => color == null;

  static const Color _dark = Color(0xFF0B0D10);
  static const Color _light = Color(0xFFFFFFFF);

  /// The colour of main buttons and selections in [brightness], and that of the
  /// text on them; null for [clear].
  ///
  /// It is lighter or darker than [color] where the text needs it.
  (Color ink, Color words)? inkFor(Brightness brightness) {
    final c = color;
    if (c == null) return null;
    final base = c.withValues(alpha: 1);
    if (brightness == Brightness.dark) {
      final ink = _toward(base, _light, (x) => x.computeLuminance() >= 0.45);
      return (ink, _dark);
    }
    if (base.computeLuminance() >= 0.4) return (base, _dark);
    final ink = _toward(
      base,
      const Color(0xFF000000),
      (x) => _contrast(x, _light) >= 4.6,
    );
    return (ink, _light);
  }

  /// [from], with as little of [to] in it as [ok] needs.
  static Color _toward(Color from, Color to, bool Function(Color) ok) {
    if (ok(from)) return from;
    var lo = 0.0;
    var hi = 1.0;
    for (var i = 0; i < 24; i++) {
      final mid = (lo + hi) / 2;
      if (ok(Color.lerp(from, to, mid)!)) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return Color.lerp(from, to, hi)!;
  }

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  @override
  bool operator ==(Object other) =>
      other is PolariscopeDye && other.color == color;

  @override
  int get hashCode => color.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('color', color, defaultValue: null));
  }
}

/// The hue of [c] in degrees, and whether [c] has enough colour for it to
/// count.
(double, bool) polariscopeHueOf(Color c) {
  final hsl = HSLColor.fromColor(c);
  return (hsl.hue, hsl.saturation > 0.25 && hsl.lightness > 0.08);
}

/// Whether two hues are less than [degrees] apart.
bool polariscopeHuesNear(double a, double b, [double degrees = 35]) {
  final d = (a - b).abs() % 360;
  return math.min(d, 360 - d) < degrees;
}
