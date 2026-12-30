import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style of a dark button or a selected day. In dark mode, where it is
/// dark text on a light surface, it is one step bolder, because it would look
/// thinner than the text beside it.
TextStyle frostedInkWord(FrostedThemeData t, TextStyle style) {
  final ink = style.color;
  if (!t.isDark || ink == null || ink.computeLuminance() >= .2) return style;
  final weight = math.min(
    900,
    (style.fontWeight ?? FontWeight.w400).value + 100,
  );
  return style.copyWith(
    fontWeight: FontWeight(weight),
    fontVariations: [
      for (final v in style.fontVariations ?? const <FontVariation>[])
        if (v.axis != 'wght') v,
      FontVariation.weight(weight.toDouble()),
    ],
  );
}

/// The colour of a check mark on [fill], a colour of your app: that of the text
/// when it can be seen on it, or else one that can.
Color frostedCheckOn(FrostedThemeData t, Color fill) {
  final under = Color.alphaBlend(fill, t.colorScheme.background);
  final words = t.colorScheme.textPrimary;
  return FrostedThemeData.contrast(words, under) >= 3
      ? words
      : frostedForegroundOn(t, under, preferred: words);
}

/// The colour of text on [fill]: the one of [preferred], white and the theme's
/// dark text colour that is easiest to read. For Frosted's own components.
Color frostedForegroundOn(FrostedThemeData t, Color fill, {Color? preferred}) {
  const white = Color(0xFFFFFFFF);
  final dark = t.isDark ? t.colorScheme.background : t.colorScheme.textPrimary;
  var best = preferred ?? white;
  for (final ink in [white, dark]) {
    if (FrostedThemeData.contrast(ink, fill) >
        FrostedThemeData.contrast(best, fill)) {
      best = ink;
    }
  }
  return best;
}
