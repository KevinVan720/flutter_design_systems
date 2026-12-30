/// How a field shows an error.
library;

import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// [well] with a red background for an [error], brighter while [focused]. The
/// border stays as it is, and the message below says what is wrong. [deep]
/// makes it stronger, for something as small as a checkbox.
GlossSurfaceDecoration glossErrorWell(
  GlossSurfaceDecoration well,
  GlossColors colors, {
  required bool error,
  required bool focused,
  double deep = 1,
}) {
  if (!error) return well;
  final day = colors.brightness == Brightness.light;
  Color gel(Color floor, double depth) => Color.lerp(
    floor,
    colors.dangerFill.withValues(alpha: floor.a),
    (depth * deep).clamp(0.0, 1.0),
  )!;
  return well.copyWith(
    top: gel(well.top, day ? 0.07 : 0.1),
    middle: gel(well.middle, day ? 0.13 : 0.16),
    bottom: gel(well.bottom, day ? 0.22 : 0.26),
    glow: colors.dangerTop.withValues(
      alpha: ((day ? 0.2 : 0.24) + (focused ? 0.2 * deep : 0)).clamp(0.0, 1.0),
    ),
    focus: colors.danger.withValues(alpha: focused ? 1 : 0),
  );
}
