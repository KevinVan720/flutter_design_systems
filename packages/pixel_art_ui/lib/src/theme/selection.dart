import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'colors.dart';

/// The wash under chosen things that are not keys (a calendar's span, a
/// wheel's band, a time field's part, words marked in a field): the theme's
/// selection colour, taken toward the background until the text on it reads at
/// 4.5:1 at least.
Color pixelSelectionWash(PixelColors colors) {
  double contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  for (var t = 0.0; t < 1; t += 0.1) {
    final wash = Color.lerp(colors.selection, colors.background, t)!;
    if (contrast(colors.text, wash) >= 4.5) return wash;
  }
  return colors.background;
}
