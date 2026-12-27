import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:ui_core/ui_core.dart';

// How Hyper's parts move. Not exported.

/// Hyper's springs and times.
abstract final class HyperMotion {
  /// A switch's knob on its way.
  static const knob = RawMotion.spring(dampingRatio: 0.6, stiffness: 330);

  /// A knob that grows under a finger.
  static const grow = RawMotion.spring(dampingRatio: 0.6, stiffness: 987);

  /// Colour that changes with a part's state.
  static const colour = RawMotion.spring(dampingRatio: 0.99, stiffness: 438.6);

  /// A press coming.
  static const pressIn = RawMotion.spring(dampingRatio: 0.99, stiffness: 1755);

  /// A press going.
  static const pressOut = RawMotion.spring(dampingRatio: 0.99, stiffness: 439);

  /// The light on glass going, once the finger is off it.
  static const lightOut = RawMotion.spring(dampingRatio: 1, stiffness: 120);

  /// A pointer coming.
  static const hoverIn = RawMotion.spring(dampingRatio: 1, stiffness: 110);

  /// A pointer going.
  static const hoverOut = RawMotion.spring(dampingRatio: 0.96, stiffness: 987);

  /// A card that sinks.
  static const sink = RawMotion.spring(dampingRatio: 0.8, stiffness: 600);

  /// A card that tilts.
  static const tilt = RawMotion.spring(dampingRatio: 0.6, stiffness: 400);

  /// A popover or a note: it springs open and goes at once.
  static const pop = RawMotion.timed(
    duration: Duration(milliseconds: 480),
    reverseDuration: Duration(milliseconds: 150),
    curve: HyperSpringCurve(0.82, 362.5, 0.48),
    reverseCurve: Cubic(0.32, 0, 0.67, 0),
  );

  /// A menu growing out of its button, and going back into it.
  static const menu = RawMotion.spring(dampingRatio: 0.86, stiffness: 273);

  /// A menu going back into its button.
  static const menuOut = RawMotion.spring(dampingRatio: 0.86, stiffness: 160);

  /// The pages of two places next to each other.
  static const places = RawMotion.spring(dampingRatio: 0.92, stiffness: 341);

  /// A dialog rising from the foot of the screen.
  static const dialog = RawMotion.spring(dampingRatio: 0.82, stiffness: 438.6);

  /// A dialog growing in the middle of a wide window.
  static const wide = RawMotion.spring(dampingRatio: 0.8, stiffness: 438.6);

  /// A dialog going.
  static const dialogOut = RawMotion.spring(dampingRatio: 1, stiffness: 900);

  /// A sheet.
  static const sheet = RawMotion.spring(dampingRatio: 0.9, stiffness: 273.4);

  /// A sheet going.
  static const sheetOut = RawMotion.spring(dampingRatio: 1, stiffness: 600);

  /// The pill under what is chosen.
  static const pill = RawMotion.spring(dampingRatio: 0.82, stiffness: 362.5);

  /// What folds, and the list at a window's side.
  static const fold = RawMotion.spring(dampingRatio: 1, stiffness: 322);

  /// The small title coming.
  static const titleIn = RawMotion.spring(dampingRatio: 1, stiffness: 438.6);

  /// The small title going.
  static const titleOut = RawMotion.spring(dampingRatio: 1, stiffness: 1755);

  /// A tick being drawn.
  static const tick = RawMotion.timed(
    duration: Duration(milliseconds: 300),
    reverseDuration: Duration(milliseconds: 150),
    curve: Cubic(0.4, 0, 0.2, 1),
  );

  /// A page let go by the finger.
  static final SpringDescription back = rawSpring(
    dampingRatio: 1,
    stiffness: 146,
  );
}

/// The time and the path of [motion] under [mode], for a part that animates by
/// time.
({Duration duration, Curve curve}) hyperTimed(
  RawMotion motion,
  RawMotionMode mode, {
  bool effects = false,
}) => (
  duration: RawMotion.durationOf(motion, mode: mode, effects: effects),
  curve: RawMotion.curveOf(motion, mode: mode, effects: effects),
);

/// A spring laid over a time, for what is moved by a curve.
class HyperSpringCurve extends Curve {
  /// The spring of [damping] and [stiffness] over [seconds].
  const HyperSpringCurve(this.damping, this.stiffness, this.seconds);

  /// How soon it rests; under 1 it goes past its end first.
  final double damping;

  /// How strong it is.
  final double stiffness;

  /// How long a time it is given.
  final double seconds;

  @override
  double transformInternal(double t) {
    final w = math.sqrt(stiffness), x = t * seconds;
    if (damping >= 1) return 1 - math.exp(-w * x) * (1 + w * x);
    final d = math.sqrt(1 - damping * damping);
    return 1 -
        math.exp(-damping * w * x) *
            (math.cos(w * d * x) + damping / d * math.sin(w * d * x));
  }
}
