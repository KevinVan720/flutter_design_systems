import '../face/face.dart';
import 'common.dart';

// What the rows of a list, a table and a tree share. Not exported.

/// How strongly a row changes when it is hovered, as a share of what other components do.
const double hyperRowHover = 0.5;

/// How strong the background of a chosen row is, as a share of `HyperColors.wash`.
const double hyperRowChosen = 0.08;

/// The surface of a row: none by default, darker while it is hovered or pressed, and grey when it is [selected].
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
