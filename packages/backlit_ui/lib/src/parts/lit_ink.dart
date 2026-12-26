import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'common.dart';

/// The colours of the light as ink: what letters and thin bars are drawn in
/// where the light stands in them, clear enough to read in both looks. Not
/// exported.
List<Color> backlitLitInks(BacklitPart part) {
  final toward = part.colors.ink;
  final share = part.colors.isDark ? 0.12 : 0.45;
  final BacklitThemeData theme = part.theme;
  return [
    for (final color in [theme.lamps.upper, theme.lamps.lower])
      Color.lerp(color, toward, share)!,
  ];
}

/// The two [inks] along x from [start], from the one to the other in [length],
/// then back again. They change over quickly: halfway between them there is
/// little colour.
ui.Shader backlitInkShader(List<Color> inks, double start, double length) =>
    ui.Gradient.linear(
      Offset(start, 0),
      Offset(start + length, 0),
      [inks.first, inks.first, inks.last, inks.last],
      const [0, 0.36, 0.64, 1],
      TileMode.mirror,
    );
