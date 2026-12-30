/// The border of a disabled component.
library;

import 'package:flutter/widgets.dart';

/// The opacity of the border when disabled.
const double expressiveDisabledOutlineOpacity = 0.12;

/// The border [side] for [states].
///
/// When it has no value of its own for disabled, it is fainter then.
BorderSide? expressiveStyleSide(
  WidgetStateProperty<BorderSide?>? side,
  Set<WidgetState> states, {
  double opacity = expressiveDisabledOutlineOpacity,
}) {
  final given = side?.resolve(states);
  if (given == null || !states.contains(WidgetState.disabled)) return given;
  final live = side!.resolve(
    <WidgetState>{...states}..remove(WidgetState.disabled),
  );
  return live == given
      ? given.copyWith(color: _faded(given.color, opacity))
      : given;
}

/// The border colour [outline] for [states].
///
/// When it has no value of its own for disabled, it is fainter then.
Color? expressiveStyleOutline(
  WidgetStateProperty<Color?>? outline,
  Set<WidgetState> states, {
  double opacity = expressiveDisabledOutlineOpacity,
}) {
  final given = outline?.resolve(states);
  if (given == null || !states.contains(WidgetState.disabled)) return given;
  final live = outline!.resolve(
    <WidgetState>{...states}..remove(WidgetState.disabled),
  );
  return live == given ? _faded(given, opacity) : given;
}

Color _faded(Color color, double opacity) =>
    color.withValues(alpha: color.a * opacity);
