import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The [shape] of [rect], larger [by] so much on all sides, with corners to
/// match.
Path brutalOutside(
  OutlinedBorder shape,
  Rect rect,
  double by,
  TextDirection direction,
) => (RawCornerBorder.maybeFrom(shape)?.outset(EdgeInsets.all(by)) ?? shape)
    .getOuterPath(rect.inflate(by), textDirection: direction);
