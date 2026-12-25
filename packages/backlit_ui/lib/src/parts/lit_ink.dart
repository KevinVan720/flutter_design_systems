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

/// [inks] along x from [start], once through in [length], then back again.
ui.Shader backlitInkShader(List<Color> inks, double start, double length) =>
    ui.Gradient.linear(Offset(start, 0), Offset(start + length, 0), inks, [
      for (var i = 0; i < inks.length; i++) i / (inks.length - 1),
    ], TileMode.mirror);
