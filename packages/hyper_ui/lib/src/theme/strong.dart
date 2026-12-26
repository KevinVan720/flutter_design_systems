import 'package:flutter/painting.dart';

import 'theme.dart';

// Not exported.

final Expando<HyperThemeData> _strong = Expando<HyperThemeData>();

/// [data] for someone who asks their system for more contrast: its colours are
/// `HyperColors.strong` and its words follow them. Asked for one it gave, it
/// gives that one back.
HyperThemeData hyperStrong(HyperThemeData data) {
  final known = _strong[data];
  if (known != null) return known;
  final strong = _stronger(data);
  _strong[strong] = strong;
  return _strong[data] = strong;
}

HyperThemeData _stronger(HyperThemeData data) {
  final was = data.colors;
  final now = was.strong;
  if (now == was) return data;
  Color? ink(Color? color) => color == was.inkMuted
      ? now.inkMuted
      : color == was.inkFaint
      ? now.inkFaint
      : color == was.label
      ? now.label
      : color;
  return data.copyWith(colors: now, textTheme: data.textTheme.recolored(ink));
}
