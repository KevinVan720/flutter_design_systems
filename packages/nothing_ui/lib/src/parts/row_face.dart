import '../surface/face.dart';
import 'common.dart';

// What the rows of a list, a table and a tree share. Not exported.

/// The face of a row: none at rest, the card a little darker under a pointer
/// or a press, and the main colour when it is the one [selected] of many. Rows
/// that are ticked are [quiet], so that a table of them stays calm.
NothingFace nothingRowFace(
  NothingPart part, {
  bool selected = false,
  bool quiet = false,
  double? radius,
}) {
  final c = part.colors;
  final round = radius ?? part.corners.group;
  if (selected) {
    return NothingFace(
      fill: quiet ? part.over(c.disc) : part.overSolid(c.main),
      radius: round,
      focusGap: nothingInside,
    );
  }
  return NothingFace(fill: part.veil, radius: round, focusGap: nothingInside);
}
