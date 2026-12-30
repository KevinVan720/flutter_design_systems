import '../light/face.dart';
import 'common.dart';

// What the rows of a list, a table and a tree share. Not exported.

/// The surface of a row: none by default, grey while it is used, and brighter
/// when [selected]. With [lit] it has light too, for the one chosen row of
/// several.
AuroraFace auroraRowFace(
  AuroraPart part, {
  bool selected = false,
  bool lit = true,
  double radius = 13,
}) {
  final c = part.colors;
  if (!selected) {
    final here = part.isOver || (part.isFocused && !part.isDisabled);
    return AuroraFace(
      fill: part.isPlain && part.isPressed ? part.raisedOver : c.piece,
      hairline: 0.05,
      radius: radius,
      opacity: here ? 1 : 0,
    );
  }
  if (part.isPlain) {
    return AuroraFace(
      fill: part.isOver ? c.chosenOver : c.chosen,
      radius: radius,
    );
  }
  return AuroraFace(
    fill: part.isOver ? part.raisedOver : c.raised,
    radius: radius,
    flare: lit
        ? const AuroraFlare(strength: 0.62, width: 0.34, height: 15)
        : null,
  );
}
