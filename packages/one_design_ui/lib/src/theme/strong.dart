import 'package:flutter/painting.dart';

import 'theme.dart';

// Not exported.

final Expando<OneThemeData> _strong = Expando<OneThemeData>();

/// [data] for someone who asks their system for more contrast: its colours are
/// `OneColors.strong` and its words follow them. Asked for one it gave, it
/// gives that one back.
OneThemeData oneStrong(OneThemeData data) {
  final known = _strong[data];
  if (known != null) return known;
  final strong = _stronger(data);
  _strong[strong] = strong;
  return _strong[data] = strong;
}

OneThemeData _stronger(OneThemeData data) {
  final was = data.colors;
  final now = was.strong;
  if (now == was) return data;
  Color? ink(Color? color) => color == was.inkMuted ? now.inkMuted : color;
  return data.copyWith(colors: now, textTheme: data.textTheme.recolored(ink));
}
