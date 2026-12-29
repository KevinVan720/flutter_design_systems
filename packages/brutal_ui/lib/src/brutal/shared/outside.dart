import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// [shape]'s outline [by] outside [rect], its corners as far away as its sides:
/// round a square corner it is square. Not exported.
Path brutalOutside(
  OutlinedBorder shape,
  Rect rect,
  double by,
  TextDirection direction,
) => (RawCornerBorder.maybeFrom(shape)?.outset(EdgeInsets.all(by)) ?? shape)
    .getOuterPath(rect.inflate(by), textDirection: direction);
