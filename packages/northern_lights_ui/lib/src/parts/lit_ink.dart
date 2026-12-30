import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawGradient;

import '../theme/theme.dart';
import 'common.dart';

/// The colours of the light for letters and thin bars, dark or light enough to
/// read.
List<Color> auroraLitInks(AuroraPart part) {
  final toward = part.colors.ink;
  final share = part.colors.isDark ? 0.18 : 0.26;
  final AuroraThemeData theme = part.theme;
  return [
    for (final color in theme.lights.colors) Color.lerp(color, toward, share)!,
  ];
}

/// A gradient of [inks] along x. It starts at [start], takes [length], and then
/// goes back.
ui.Shader auroraInkShader(List<Color> inks, double start, double length) =>
    RawGradient.linear(Offset(start, 0), Offset(start + length, 0), inks, [
      for (var i = 0; i < inks.length; i++) i / (inks.length - 1),
    ], TileMode.mirror);
