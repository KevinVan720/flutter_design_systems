import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../theme/effects.dart';
import 'face.dart';
import 'lamps.dart';

// How the numbers of a piece's light move. Light has no weight: it comes up
// quickly and cools down slowly, each number closing on its goal by the same
// share in the same time, and never goes past it. Not exported.

/// What a piece's light moves toward.
class BacklitGoal {
  /// A goal of [face] in the states given.
  const BacklitGoal({
    required this.face,
    required this.lamps,
    required this.effects,
    this.hovered = false,
    this.pressed = false,
    this.busy = false,
    this.still = false,
  });

  /// The face at rest in its states.
  final BacklitFace face;

  /// Its lamps' colours.
  final BacklitLamps lamps;

  /// How much of the light shows.
  final BacklitEffects effects;

  /// Whether a pointer is over it, a press on it, work going on in it.
  final bool hovered, pressed, busy;

  /// Reduce Motion: nothing travels.
  final bool still;

  @override
  bool operator ==(Object other) =>
      other is BacklitGoal &&
      other.face == face &&
      other.lamps == lamps &&
      other.effects == effects &&
      other.hovered == hovered &&
      other.pressed == pressed &&
      other.busy == busy &&
      other.still == still;

  @override
  int get hashCode =>
      Object.hash(face, lamps, effects, hovered, pressed, busy, still);
}

/// The numbers of one piece's light, and how they close on their [goal].
class BacklitMotion {
  /// Stands at [goal].
  BacklitMotion(this.goal) {
    land();
  }

  /// What the numbers move toward.
  BacklitGoal goal;

  /// The piece's size.
  Size size = Size.zero;

  /// The pointer, from the piece's top left; null until one has been over it.
  Offset? pointer;

  /// The face's colour and the piece's opacity.
  double red = 0, green = 0, blue = 0, alpha = 1, opacity = 1;

  /// The amount of light; the lamp's own, what a pointer adds, what runs
  /// round; how far the panel is from the wall; the line of focus.
  double light = 0, power = 0, touch = 0, busy = 0, gap = 9, line = 0;

  /// How far an opening is on, and up to where it is filled.
  double on = 0, level = 0;

  /// The upper and the lower lamp's colours.
  final List<double> colors = List<double>.filled(6, 0);

  /// The pointer's place as the light follows it.
  Offset follow = Offset.zero;
  bool _placed = false;

  /// How far round the edge a busy piece's light is, 0 to 1.
  double head = 0;

  /// All the light there is outside a panel or round an opening's rim.
  double get shine => light * (power + touch + busy);

  /// Puts every number at its goal.
  void land() => step(double.infinity);

  /// Takes the face's colour at once, for a theme that changed: the words on
  /// it have changed already.
  void recolor() {
    final fill = goal.face.fill;
    red = fill.r;
    green = fill.g;
    blue = fill.b;
    alpha = fill.a;
    _lamp(goal.lamps, (_, to) => to);
  }

  void _lamp(BacklitLamps lamps, double Function(double from, double to) go) {
    final a = lamps.upper;
    final b = lamps.lower;
    colors[0] = go(colors[0], a.r);
    colors[1] = go(colors[1], a.g);
    colors[2] = go(colors[2], a.b);
    colors[3] = go(colors[3], b.r);
    colors[4] = go(colors[4], b.g);
    colors[5] = go(colors[5], b.b);
  }

  /// Whether light runs round the edge, which goes on for as long as the piece
  /// works.
  bool get runs => busy > 0.003 && !goal.still && goal.effects.run! > 0;

  /// Moves every number on by [ms]; whether any still has a way to go. The
  /// light that [runs] has none.
  bool step(double ms) {
    final g = goal;
    // Under Reduce Motion only colour passes, and it does so quickly.
    if (g.still) ms *= 3;
    final face = g.face;
    final effects = g.effects;
    var live = false;
    double go(double from, double to, double tau, [double near = 0.004]) {
      final way = to - from;
      if (way.abs() < near || ms == double.infinity) return to;
      live = true;
      return from + way * (1 - math.exp(-ms / tau));
    }

    // Under Reduce Motion light goes as fast as it comes, and stays put.
    double turn(double from, double to, double up, double down) =>
        go(from, to, to > from ? up : (g.still ? up : down));

    red = go(red, face.fill.r, 70);
    green = go(green, face.fill.g, 70);
    blue = go(blue, face.fill.b, 70);
    alpha = go(alpha, face.fill.a, 70);
    opacity = turn(opacity, face.opacity, 60, 130);
    line = turn(line, face.line, 40, 160);
    light = turn(light, effects.light!, 70, 90);
    _lamp(g.lamps, (from, to) => go(from, to, 90));

    var powerTo = face.lamp?.power ?? 0;
    if (face.line > 0) powerTo = math.max(powerTo, 0.6 * face.line);
    var touchTo = 0.0;
    if (g.hovered) touchTo = (face.isOpening ? 0.3 : 0.5) * effects.hover!;
    if (g.pressed) touchTo = face.isOpening ? 0.6 : 0.8;
    touchTo *= face.touch;
    var busyTo = g.busy ? 1.0 : 0.0;
    if (g.still || effects.run == 0) {
      // Work shows as an even light.
      if (g.busy) powerTo = math.max(powerTo, 0.6);
      busyTo = 0;
    }
    if (g.still && touchTo > 0) {
      // The whole edge comes on rather than following the pointer.
      powerTo = math.max(powerTo, touchTo * 0.8);
      touchTo = 0;
    }
    power = turn(power, powerTo, 55, 300);
    touch = turn(touch, touchTo, 45, 330);
    busy = turn(busy, busyTo, 140, 480);

    final away = face.distance * effects.gap!;
    gap = g.pressed && face.touch > 0 && !g.still
        ? go(gap, away * (1 - 0.7 * effects.press!), 38, 0.02)
        : go(gap, away, 150, 0.02);

    on = turn(on, face.level > 0 ? 1 : 0, 70, 260);
    if (face.level > 0) {
      // What has just come on is there at once; it doesn't grow.
      level = on < 0.02 && !face.isUpward
          ? face.level
          : go(level, face.level, g.still ? 1 : (face.follows ? 9 : 150));
    }

    final p = pointer;
    if (p != null) {
      if (!_placed || touch < 0.05) {
        // The light begins where the pointer is.
        follow = p;
        _placed = true;
      } else {
        follow = Offset(
          go(follow.dx, p.dx, 34, 0.1),
          go(follow.dy, p.dy, 34, 0.1),
        );
      }
    } else if (!_placed) {
      follow = size.center(Offset.zero);
    }

    if (runs && ms != double.infinity) {
      // As long a way in the same time: a wide piece's light runs faster, up
      // to a point.
      final round = math.max(2 * (size.width + size.height), 1.0);
      head =
          (head +
              ms * (round / 2600).clamp(0.22, 0.62) * effects.run! / round) %
          1;
    }
    return live;
  }

  /// A press that ended here answers with a short rise of light, even when
  /// nothing else changes.
  void flash() {
    if (goal.face.isOpening || goal.face.touch == 0) return;
    final rest = goal.face.lamp?.power ?? 0;
    power = math.max(power, rest + 0.4 * goal.face.touch);
  }
}
