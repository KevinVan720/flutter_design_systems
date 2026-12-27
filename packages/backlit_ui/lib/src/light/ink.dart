import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart' show Matrix4;

import '../theme/colors.dart';
import '../theme/effects.dart';
import 'lamps.dart';

// The light in an opening as plain paint, for shapes the program doesn't draw:
// a ring, a line, a wedge. Not exported.

double _linear(double c) => math.pow(c, 2.2).toDouble();
double _screen(double c) => math.pow(c.clamp(0.0, 1.0), 1 / 2.2).toDouble();

/// The colours along an opening that is full of [lamps]' light, from where it
/// begins to where its value ends: on a dark wall it gets paler towards the
/// end, on a light one deeper. Without light it is [BacklitColors.value] all
/// along.
List<Color> backlitFilling(
  BacklitColors colors,
  BacklitLamps lamps,
  BacklitEffects effects, {
  int steps = 6,
}) {
  final light = effects.light!;
  if (light <= 0) return List.filled(steps, colors.value);
  final share = 0.55 + 0.45 * (light * effects.upper!).clamp(0.0, 1.0);
  return [
    for (var i = 0; i < steps; i++)
      _at(math.pow(i / (steps - 1), 1.5).toDouble(), colors, lamps, share),
  ];
}

Color _at(double lead, BacklitColors colors, BacklitLamps lamps, double share) {
  // Mostly the upper lamp, as in every opening.
  double channel(double upper, double lower, double open) {
    final lamp = _linear(upper) * 0.88 + _linear(lower) * 0.12;
    final lit = colors.isDark
        ? math.pow(lamp, 0.92 - 0.72 * lead) * (0.92 + 0.08 * lead)
        : math.pow(lamp, 0.45 + 0.5 * lead);
    return _screen(_linear(open) * (1 - share) + lit * share);
  }

  final upper = lamps.upper, lower = lamps.lower, open = colors.open;
  return Color.from(
    alpha: 1,
    red: channel(upper.r, lower.r, open.r),
    green: channel(upper.g, lower.g, open.g),
    blue: channel(upper.b, lower.b, open.b),
  );
}

/// [colors] round [middle], from [start] on over [sweep].
Shader backlitSweep(
  Offset middle,
  List<Color> colors,
  double start,
  double sweep,
) {
  // The first and the last colour meet halfway round the rest of the circle,
  // out of the way of the line's round ends.
  final rest = math.max(0.0, 2 * math.pi - sweep) / 2;
  return ui.Gradient.sweep(
    middle,
    colors,
    [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
    TileMode.clamp,
    rest,
    rest + math.max(sweep, 0.001),
    (Matrix4.translationValues(middle.dx, middle.dy, 0)
          ..rotateZ(start - rest)
          ..translateByDouble(-middle.dx, -middle.dy, 0, 1))
        .storage,
  );
}
