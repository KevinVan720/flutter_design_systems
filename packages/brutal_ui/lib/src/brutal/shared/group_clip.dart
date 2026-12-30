/// Cuts the cells of a group to its shape.
library;

import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// [child], a group, cut to its [shape] or that of the [theme]. A square group
/// isn't cut.
Widget brutalShapedClip(
  BrutalThemeData theme,
  Widget child, {
  OutlinedBorder? shape,
}) => (shape ?? theme.shape) == null
    ? child
    : brutalClip(theme, shape: shape, child: child);
