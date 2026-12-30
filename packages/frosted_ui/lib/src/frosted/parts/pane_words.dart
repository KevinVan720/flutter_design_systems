import 'dart:ui' show Color;

import '../theme.dart';

/// The colour of quieter text on a surface in [hue]: [FrostedHue.quiet], or
/// [FrostedHue.note] when [note]. Another [color] gets the same opacity. For
/// Frosted's own components.
Color frostedPaneQuiet(FrostedHue hue, {Color? color, bool note = false}) {
  if (color == null || color == hue.foreground) {
    return note ? hue.note : hue.quiet;
  }
  return color.withValues(alpha: color.a * (note ? .8 : .72));
}
