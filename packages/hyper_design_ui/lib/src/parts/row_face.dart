import '../face/face.dart';
import 'common.dart';

// What the rows of a list, a table and a tree share. Not exported.

/// How strongly a pointer darkens a row, and a choice beside the chosen one: less
/// than being chosen does, and less than the page is darker than a card.
const double hyperRowHover = 0.5;

/// How much of the wash lies on a row that is chosen.
const double hyperRowChosen = 0.08;

/// The face of a row that is pressed: none at rest, darker under a pointer or a
/// press, and a pale grey of its own when it is [selected].
HyperFace hyperRowFace(
  HyperPart part, {
  bool selected = false,
  double radius = 0,
}) => HyperFace(
  fill: selected
      ? part.colors.wash.withValues(alpha: hyperRowChosen)
      : part.colors.wash.withValues(alpha: 0),
  radius: radius,
  lineGap: -2.5,
);
