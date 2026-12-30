import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../theme/effects.dart';
import 'face.dart';

// How the numbers of a piece's light move. Light has no weight: it comes
// quickly, stays a moment and goes slowly, each number closing on its goal by
// the same share in the same time. Not exported.

/// What the light of a surface moves to.
class AuroraGoal {
  /// A surface in the given states.
  const AuroraGoal({
    required this.face,
    required this.effects,
    this.hovered = false,
    this.pressed = false,
    this.busy = false,
    this.running = false,
    this.still = false,
  });

  /// How the surface looks.
  final AuroraFace face;

  /// The settings of the light.
  final AuroraEffects effects;

  /// Whether it is hovered, pressed or working.
  final bool hovered, pressed, busy;

  /// Whether it stands for something that is running: its colours move slowly.
  final bool running;

  /// Whether nothing moves, as with reduced motion.
  final bool still;

  @override
  bool operator ==(Object other) =>
      other is AuroraGoal &&
      other.face == face &&
      other.effects == effects &&
      other.hovered == hovered &&
      other.pressed == pressed &&
      other.busy == busy &&
      other.running == running &&
      other.still == still;

  @override
  int get hashCode =>
      Object.hash(face, effects, hovered, pressed, busy, running, still);
}

/// The numbers of a surface's light, and how they change toward the [goal].
class AuroraMotion {
  /// The numbers of [goal].
  AuroraMotion(this.goal) {
    land();
  }

  /// What the numbers change to.
  AuroraGoal goal;

  /// The size of the surface.
  Size size = Size.zero;

  /// Where the pointer is on the surface; null until there was one.
  Offset? pointer;

  /// Where the text caret is, from the left; null without one.
  double? caret;

  /// The background colour.
  double red = 0, green = 0, blue = 0, alpha = 1;

  /// The outline, the focus line and the opacity.
  double hairline = 0, line = 0, opacity = 1;

  /// How strong the light is: in all, at one edge, around the whole edge, under
  /// the pointer, and while it is working.
  double light = 0, flare = 0, open = 0, touch = 0, busy = 0;

  /// The strength and the radius of the light that a press starts.
  double ring = 0, reach = 0;

  /// Where that press was.
  Offset middle = Offset.zero;

  /// How much the light at the edge has grown under the pointer, and where its
  /// middle is.
  double grown = 1, at = 0;

  /// Where the light is that follows the pointer.
  Offset follow = Offset.zero;
  bool _placed = false;

  /// How far around the edge the light of a working surface is, from 0 to 1.
  double head = 0.62;

  /// The time of the slow movement, in seconds.
  double phase = 0;

  /// The last light at the edge, while it goes out.
  AuroraFlare? shape;

  /// Whether there is any light to draw.
  bool get lit => light > 0.003 && flare + open + touch + ring + busy > 0.003;

  double get _goalAt {
    final w = size.width;
    final at = caret;
    if (at != null) {
      final room = math.max(w / 2 - 18, 0.0);
      return (at - w / 2).clamp(-room, room);
    }
    final p = pointer;
    if ((goal.hovered || goal.pressed) &&
        p != null &&
        w > 0 &&
        !goal.still &&
        (goal.face.flare?.followsPointer ?? false)) {
      return ((p.dx - w / 2) / w).clamp(-0.5, 0.5) * w * 0.9;
    }
    return 0;
  }

  /// Sets all numbers to those of the goal.
  void land() => step(double.infinity);

  /// Takes the background colour of the goal at once, as when the theme
  /// changes.
  void recolor() {
    final fill = goal.face.fill;
    red = fill.r;
    green = fill.g;
    blue = fill.b;
    alpha = fill.a;
  }

  /// Whether light runs around the edge because the surface is working.
  bool get runs => busy > 0.003 && !goal.still;

  /// Changes all numbers for [ms] milliseconds, and returns whether any of them
  /// isn't at its goal yet.
  bool step(double ms) {
    final g = goal;
    // Under Reduce Motion only colour passes, and it has in a sixth of a second.
    if (g.still) ms *= 3;
    final face = g.face;
    var live = false;
    // Under Reduce Motion light goes as fast as it comes, and stays put.
    final rest = g.still ? 50.0 : 380.0;
    double go(double from, double to, double tau, [double near = 0.002]) {
      final way = to - from;
      if (way.abs() < near || ms == double.infinity) return to;
      live = true;
      return from + way * (1 - math.exp(-ms / tau));
    }

    double turn(
      double from,
      double to,
      double up,
      double down, [
      double near = 0.002,
    ]) => go(from, to, to > from ? up : down, near);

    red = go(red, face.fill.r, 60);
    green = go(green, face.fill.g, 60);
    blue = go(blue, face.fill.b, 60);
    // Where the chosen one's piece comes, a place's own box makes way at once.
    alpha = go(
      alpha,
      face.fill.a,
      face.fill.a == 0 && face.reach == 0 ? 12 : 60,
    );
    hairline = turn(hairline, face.hairline, 60, g.still ? 60 : 160);
    line = turn(line, face.line, 36, g.still ? 50 : 140);
    opacity = turn(opacity, face.opacity, 45, g.still ? 60 : 200);
    light = turn(light, g.effects.light ?? 1, 70, 90);

    final wanted = face.flare;
    if (wanted != null) shape = wanted;
    flare = turn(flare, wanted?.strength ?? 0, 70, rest);
    if (wanted == null && flare == 0) shape = null;
    var openTo = face.open;
    var touchTo = 0.0;
    var grownTo = 1.0;
    final grows = wanted?.followsPointer ?? false;
    if (face.reach > 0 && caret == null) {
      if (g.hovered) touchTo = grows ? 0.35 : 0.62;
      if (g.pressed) touchTo = grows ? 0.8 : 1.25;
      touchTo *= face.reach;
      if (grows && g.hovered) grownTo = 1.35;
      if (grows && g.pressed) grownTo = 2.1;
    }
    if (g.still && touchTo > 0) {
      // The edge opens evenly rather than following the pointer.
      openTo = math.max(openTo, touchTo * 0.6);
      touchTo = 0;
      grownTo = 1;
    }
    open = turn(open, openTo, 70, rest);
    touch = turn(touch, touchTo, 70, rest);
    grown = turn(grown, grownTo, 80, 260);
    busy = turn(busy, g.busy ? 1 : 0, g.still ? 50 : 200, g.still ? 50 : 260);
    // A flare comes on where it belongs, and goes out where it was.
    if (flare < 0.08 && caret != null) at = _goalAt;
    if (wanted != null) at = go(at, _goalAt, caret != null ? 44 : 70, 0.1);

    final p = pointer;
    if (p != null) {
      if (!_placed || touch < 0.05) {
        // The light begins where the pointer is.
        follow = p;
        _placed = true;
      } else {
        follow = Offset(
          go(follow.dx, p.dx, 26, 0.1),
          go(follow.dy, p.dy, 26, 0.1),
        );
      }
    } else if (!_placed) {
      follow = Offset(size.width / 2, size.height * 0.86);
    }

    if (ring > 0) {
      if (ms == double.infinity) {
        ring = 0;
      } else {
        reach += ms * 0.55;
        ring *= math.exp(-ms / 260);
        if (ring < 0.004) ring = 0;
        live = true;
      }
    }
    if (runs && ms != double.infinity) {
      final round = 2 * (size.width + size.height);
      head = (head + ms / (1500 + round * 0.62).clamp(1700, 3000)) % 1;
    }
    if (g.running && ms != double.infinity) drift(ms);
    return live;
  }

  /// Changes only the slow movement, for [ms] milliseconds.
  void drift(double ms) {
    if (!goal.still) phase += ms / 1000 * (goal.effects.drift ?? 1);
  }

  /// Starts the light of a press at [from], or in the middle.
  void spread([Offset? from]) {
    if (goal.still || goal.face.reach == 0) return;
    middle = from ?? size.center(Offset.zero);
    ring = goal.face.reach;
    reach = 8;
  }
}
