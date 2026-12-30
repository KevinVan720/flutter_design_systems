import '../surface/face.dart';
import 'common.dart';

// What the rows of a list, a table and a tree share. Not exported.

/// The surface of a row: none by default, a little darker while it is used, and
/// the main colour when [selected]. Rows with a checkbox are [quiet]: they have
/// only a grey background then.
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
