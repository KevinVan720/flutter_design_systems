import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The border from the styles of a component, apart from the rest.
extension BrutalStateRule on RawStyleOf {
  /// The colour of the border. With an error it is the danger colour, and when disabled a paler one, unless the style
  /// gives one for that state.
  Color? ruleColor(BrutalColors colors) {
    final line = side?.color;
    final rim = sideColor;
    if (line == null && rim == null) return null;
    final disabled = states.contains(WidgetState.disabled);
    if (!disabled && !states.contains(WidgetState.error)) return line ?? rim;
    final rest = at(
      states.difference(const {WidgetState.error, WidgetState.disabled}),
    );
    if (line != null && line != rest.side?.color) return line;
    if (rim != null && rim != rest.sideColor) return rim;
    if (!disabled) return colors.danger;
    // Brutal fades disabled ink 45% toward its paper, as on an inverted row.
    final app = line ?? rim!;
    return Color.lerp(app, colors.paper.withValues(alpha: app.a), .45);
  }

  /// The width of the border, or [fallback] when the styles have none.
  double ruleWidth(double fallback) {
    final line = side;
    if (line == null) return fallback;
    return line.style == BorderStyle.none ? 0 : line.width;
  }
}
