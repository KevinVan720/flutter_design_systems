/// Where the line of a frame is.
library;

import 'dart:math' as math;

import '../grid.dart';
import 'box.dart';

/// The distance from the middle of a cell to the outer line of a double frame, on whole pixels.
double termFrameStep(double centre, double half, double stroke) {
  if (half < 0.01) return 0;
  final off = (centre - stroke / 2) % 1;
  return math.max(0, (half - off).roundToDouble() + off);
}

/// The distance from the side of a double frame to its outer line.
double termRaisedEdge(TermGrid grid, double stroke) {
  final middle = grid.cellWidth / 2;
  final step = termFrameStep(middle, termDoubleGap(grid, stroke) / 2, stroke);
  return math.max(0, middle - step - stroke / 2);
}
