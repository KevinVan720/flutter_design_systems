/// How things appear and go.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../motion.dart';
import '../theme.dart' show ExpressiveMotionScheme;

/// The theme's spring for [key], or none when the theme has no motion.
RawMotion expressiveMotionOf(BuildContext context, ExpressiveMotionKey key) {
  final motion = ExpressiveMotion.of(context);
  return motion.scheme == ExpressiveMotionScheme.none
      ? RawMotion.none
      : motion.tokenOf(key);
}

/// [child] that appears in the second half of [presence], after what it
/// replaces is gone.
///
/// Set [grows] to false for a wide row.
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
