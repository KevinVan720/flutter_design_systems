import 'package:flutter/painting.dart';

import '../theme/colors.dart';

HyperColors? _of;
Color? _from, _ring;

/// The colour of the keyboard's line, and of the frame of a field with the
/// caret: [accent], as much darker by day or lighter by night as it takes to
/// stand out 3 to 1 on every ground of [colors]. Not exported.
Color hyperRing(HyperColors colors, Color accent) {
  // On a scene the ground is a picture's, and the accent white.
  if (colors.isScene) return accent;
  if (_ring case final known? when _of == colors && _from == accent) {
    return known;
  }
  final grounds = [
    for (final ground in [
      colors.page,
      colors.card,
      colors.cardOnSheet,
      colors.fill,
      colors.fillOnCard,
    ])
      Color.alphaBlend(ground, colors.page).computeLuminance(),
  ]..sort();
  final hardest = colors.isDark ? grounds.last : grounds.first;
  final end = colors.isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  var ring = accent;
  for (var share = 0.03; share < 1; share += 0.03) {
    final own = ring.computeLuminance() + 0.05, theirs = hardest + 0.05;
    if ((own > theirs ? own / theirs : theirs / own) >= 3.05) break;
    ring = Color.lerp(accent, end, share)!;
  }
  _of = colors;
  _from = accent;
  return _ring = ring;
}
