import '../light/face.dart';
import 'button.dart' show backlitChosenLamp;
import 'common.dart';

// What the rows of a list, a table and a tree share. Not exported.

/// The face of a row that is pressed: none at rest, a grey piece under a
/// pointer, a press or the keyboard, and a brighter one when it is
/// [selected]. The one row chosen of many is [lit] from below; rows that are
/// ticked are not, so that a table of them stays grey.
BacklitFace backlitRowFace(
  BacklitPart part, {
  bool selected = false,
  bool lit = true,
  double radius = 18,
}) {
  final here = part.isOver || (part.isFocused && !part.isDisabled);
  return BacklitFace(
    fill: selected || part.isPressed || part.isPlain
        ? part.raised
        : part.colors.panel,
    radius: radius,
    gap: 7,
    touch: 0.7,
    opacity: selected || here ? 1 : 0,
    lamp: selected && lit && !part.isPlain ? backlitChosenLamp : null,
  );
}
