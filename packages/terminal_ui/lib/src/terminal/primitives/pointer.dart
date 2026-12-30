/// The colour of a control under a mouse.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Whether a mouse is over a control that isn't disabled.
bool termHovered(Set<WidgetState> states) =>
    states.contains(WidgetState.hovered) &&
    !states.contains(WidgetState.disabled);

/// [rest], or [to] while a mouse is over the control; null takes the accent
/// colour.
Color termHoverTextColor(
  TermThemeData theme,
  Color rest,
  Set<WidgetState> states, {
  Color? to,
}) => termHovered(states) ? to ?? theme.accent : rest;
