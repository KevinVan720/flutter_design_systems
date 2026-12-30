// What a pointer does to a part's light. Not exported: the look's own parts read it.
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// How bright the light round a component is under the pointer, compared with that of the keyboard focus.
const double studioPointerLight = 0.4;

/// The light round a component in [states]: full with the keyboard focus, faint under the pointer, and none when it is
/// pressed or disabled.
Color studioEdgeLight(StudioColors c, Set<WidgetState> states) {
  if (states.contains(WidgetState.focused)) return c.focusRing;
  final warming =
      states.contains(WidgetState.hovered) &&
      !states.contains(WidgetState.disabled) &&
      !states.contains(WidgetState.pressed);
  return c.focusRing.withValues(alpha: warming ? studioPointerLight : 0);
}
