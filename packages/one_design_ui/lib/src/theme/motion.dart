import 'package:flutter/animation.dart';
import 'package:ui_core/ui_core.dart';

// How One UI's parts move. Not exported.

/// One UI's curve and times: what moves runs on one curve, small things in 100
/// to 250 ms, larger ones in 250 to 350 and a whole page in 350 to 500; what
/// only fades does so evenly.
abstract final class OneMotion {
  /// The curve of everything that moves.
  static const Curve curve = Cubic(0.22, 0.25, 0, 1);

  // As a way back is given: read from its end.
  static const Curve _back = Cubic(1, 0, 0.78, 0.75);

  // What is quick from the start and long in coming to rest.
  static const Curve _out = Cubic(0.17, 0.17, 0.2, 1);

  /// A switch's knob on its way.
  static const knob = RawMotion.timed(
    duration: Duration(milliseconds: 240),
    curve: _out,
    reverseCurve: Cubic(0.8, 0, 0.83, 0.83),
  );

  /// A ring round a knob that is held.
  static const grow = RawMotion.spring(dampingRatio: 1, stiffness: 900);

  /// Colour that changes with a part's state.
  static const colour = RawMotion.spring(dampingRatio: 1, stiffness: 2200);

  /// A press coming.
  static const pressIn = RawMotion.spring(dampingRatio: 1, stiffness: 2600);

  /// A press going, a pointer coming or going.
  static const pressOut = RawMotion.spring(dampingRatio: 1, stiffness: 300);

  /// A button let go, getting its size back.
  static const comesBack = RawMotion.spring(dampingRatio: 1, stiffness: 1200);

  /// A menu, a popover or a command list.
  static const pop = RawMotion.timed(
    duration: Duration(milliseconds: 230),
    reverseDuration: Duration(milliseconds: 140),
    curve: _out,
    reverseCurve: Curves.linear,
    exact: true,
  );

  /// A dialog, and the dark behind it, which comes and goes evenly.
  static const dialog = RawMotion.timed(
    duration: Duration(milliseconds: 290),
    curve: Curves.linear,
    exact: true,
  );

  /// How the dialog itself comes in that time.
  static const Curve dialogCurve = Cubic(0.33, 1, 0.68, 1);

  /// A sheet, and the list at a window's side.
  static const sheet = RawMotion.timed(
    duration: Duration(milliseconds: 350),
    curve: curve,
    reverseCurve: _back,
  );

  /// The pill under what is chosen.
  static const pill = RawMotion.timed(
    duration: Duration(milliseconds: 200),
    curve: curve,
    reverseCurve: _back,
  );

  /// What folds.
  static const fold = RawMotion.timed(
    duration: Duration(milliseconds: 300),
    curve: curve,
    reverseCurve: _back,
  );

  /// A note at the foot of the page.
  static const fade = RawMotion.timed(
    duration: Duration(milliseconds: 400),
    reverseDuration: Duration(milliseconds: 250),
    curve: Curves.linear,
  );

  /// A tick being drawn.
  static const tick = RawMotion.timed(
    duration: Duration(milliseconds: 290),
    reverseDuration: Duration(milliseconds: 200),
    curve: curve,
    reverseCurve: _back,
  );

  /// A page coming over another.
  static const page = Duration(milliseconds: 370);

  /// The same page going back.
  static const pageBack = Duration(milliseconds: 340);

  /// How it goes back: it sets off a little slower than it came.
  static const Curve pageBackCurve = Cubic(0.25, 0.05, 0.1, 1);

  /// A page coming in where it stands, as a search does.
  static const pageFade = Duration(milliseconds: 150);
}

/// The time and the path of [motion] under [mode], for a part that animates by
/// time.
({Duration duration, Curve curve}) oneTimed(
  RawMotion motion,
  RawMotionMode mode, {
  bool effects = false,
}) => (
  duration: RawMotion.durationOf(motion, mode: mode, effects: effects),
  curve: RawMotion.curveOf(motion, mode: mode, effects: effects),
);
