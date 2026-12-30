import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'own_pointer.dart';
import 'panel.dart';

/// The size of the knob under the pointer and with the keyboard focus, as a
/// factor.
const double frostedKnobPointed = 1.09, frostedKnobHeld = 1.18;

/// The knob of a slider in [states]. It becomes a little larger under the
/// pointer and while pressed, and larger still, with a shadow, with the
/// keyboard focus.
Widget frostedKnobFor(
  BuildContext context,
  Set<WidgetState> states,
  Widget face, {
  required double radius,
  OutlinedBorder? shape,
}) {
  final motion = FrostedMotion.of(context);
  return FrostedOwnPointer(
    child: AnimatedScale(
      scale: states.contains(WidgetState.focused)
          ? frostedKnobHeld
          : frostedPointed(states)
          ? frostedKnobPointed
          : 1,
      duration: motion.fast,
      curve: motion.curve,
      child: frostedRingFor(states, face, radius: radius, shape: shape),
    ),
  );
}
