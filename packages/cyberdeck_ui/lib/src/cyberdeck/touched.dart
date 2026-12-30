import 'package:flutter/widgets.dart';

import 'cut.dart';
import 'theme.dart';

/// Whether something is hovered or pressed.
bool cyberdeckTouched(Set<WidgetState> states) =>
    !states.contains(WidgetState.disabled) &&
    (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed));

/// The background [rest] while it is hovered or pressed: with a little of the
/// text colour.
Color cyberdeckTouchedFill(
  CyberdeckColors c,
  Set<WidgetState> states,
  Color rest,
) {
  if (states.contains(WidgetState.disabled)) return rest;
  if (states.contains(WidgetState.pressed)) {
    return cyberdeckOver(rest, c.text, 0.18);
  }
  if (states.contains(WidgetState.hovered)) {
    return cyberdeckOver(rest, c.text, 0.09);
  }
  return rest;
}
