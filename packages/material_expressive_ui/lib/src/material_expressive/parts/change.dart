/// How the parts for change move: on Material's springs, each piece by its fade
/// through.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../motion.dart';
import '../theme.dart' show ExpressiveMotionScheme;

/// The theme's spring [key], for ui_core's parts; none where the theme has
/// turned its motion off.
RawMotion expressiveMotionOf(BuildContext context, ExpressiveMotionKey key) {
  final motion = ExpressiveMotion.of(context);
  return motion.scheme == ExpressiveMotionScheme.none
      ? RawMotion.none
      : motion.tokenOf(key);
}

/// [child] in the second half of its [presence], growing the last bit: so of
/// two pieces changing places the old one is gone before the new one shows.
///
/// A row as wide as its list keeps its size ([grows] false): growing from the
/// middle, its start would come in from the side.
Widget expressiveFadeThrough(
  Animation<double> presence,
  Widget child, {
  bool grows = true,
}) => AnimatedBuilder(
  animation: presence,
  child: child,
  builder: (context, child) => Opacity(
    opacity: (presence.value * 2 - 1).clamp(0.0, 1.0),
    child: grows
        ? Transform.scale(
            scale:
                _startScale + (1 - _startScale) * math.max(0, presence.value),
            child: child,
          )
        : child,
  ),
);

// Where the piece that comes in starts, Material's fade through.
const double _startScale = 0.92;
