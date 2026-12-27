import '../face/face.dart';
import 'common.dart';

// What the rows of a list, a table and a tree share. Not exported.

/// The face of a row that is pressed: none at rest, darker under a pointer or a
/// press, and a pale grey of its own when it is [selected].
OneFace oneRowFace(OnePart part, {bool selected = false, double radius = 0}) =>
    OneFace(
      fill: selected
          ? part.colors.wash.withValues(alpha: 0.06)
          : part.colors.wash.withValues(alpha: 0),
      radius: radius,
      lineGap: -3,
    );
