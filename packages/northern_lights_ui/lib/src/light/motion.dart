import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../theme/effects.dart';
import 'face.dart';

// How the numbers of a piece's light move. Light has no weight: it comes
// quickly, stays a moment and goes slowly, each number closing on its goal by
// the same share in the same time. Not exported.

/// What a piece's light moves toward.
class AuroraGoal {
  /// A goal of [face] in the states given.
  const AuroraGoal({
    required this.face,
    required this.effects,
    this.hovered = false,
    this.pressed = false,
    this.busy = false,
    this.running = false,
    this.still = false,
  });

  /// The face at rest in its states.
  final AuroraFace face;

  /// How much of the light shows.
  final AuroraEffects effects;

  /// Whether a pointer is over it, a press on it, work going on in it.
  final bool hovered, pressed, busy;

  /// Whether it stands for something that goes on: its colours drift.
  final bool running;

  /// Reduce Motion: nothing travels.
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

/// The numbers of one piece's light, and how they close on their [goal].
class AuroraMotion {
  /// Stands at [goal].
  AuroraMotion(this.goal) {
    land();
  }

  /// What the numbers move toward.
  AuroraGoal goal;

  /// The piece's size, for places given as shares of it.
  Size size = Size.zero;

  /// The pointer, from the piece's top left; null until one has been over it.
  Offset? pointer;

  /// Where the caret stands, from the piece's left; null when there is none.
  double? caret;

  /// The face's grey.
  double red = 0, green = 0, blue = 0, alpha = 1;

  /// The hairline, the focus line and the opacity.
  double hairline = 0, line = 0, opacity = 1;

  /// The amount of light, of the flare, of the whole edge, under the pointer,
  /// and round a busy piece.
  double light = 0, flare = 0, open = 0, touch = 0, busy = 0;

  /// The ring a press sends out: its strength, its radius and its middle.
  double ring = 0, reach = 0;

  /// The ring's middle, from the piece's top left.
  Offset middle = Offset.zero;

  /// How much the flare has grown under a pointer, and its middle from the
  /// piece's.
  double grown = 1, at = 0;

  /// The pointer's place as the light follows it.
  Offset follow = Offset.zero;
  bool _placed = false;

  /// How far round the edge a busy piece's light is, 0 to 1.
  double head = 0.62;

  /// The drift's own time, in seconds.
  double phase = 0;

  /// The last flare, drawn on while it goes.
  AuroraFlare? shape;

  /// Whether the program has anything to draw.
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

  /// Puts every number at its goal.
  void land() => step(double.infinity);

  /// Takes the face's grey at once, for a theme that changed: the words on it
  /// have changed already.
  void recolor() {
    final fill = goal.face.fill;
    red = fill.r;
    green = fill.g;
    blue = fill.b;
    alpha = fill.a;
  }

  /// Whether light runs round the edge, which goes on for as long as the piece
  /// works.
  bool get runs => busy > 0.003 && !goal.still;

  /// Moves every number on by [ms]; whether any still has a way to go. The
  /// light that [runs] has none.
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

  /// Moves only the slow drift of a running piece on by [ms].
  void drift(double ms) {
    if (!goal.still) phase += ms / 1000 * (goal.effects.drift ?? 1);
  }

  /// Sends an opening out along the edge from [from], or from the middle.
  void spread([Offset? from]) {
    if (goal.still || goal.face.reach == 0) return;
    middle = from ?? size.center(Offset.zero);
    ring = goal.face.reach;
    reach = 8;
  }
}
