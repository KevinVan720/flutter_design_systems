import 'package:flutter/painting.dart';

import 'colors.dart';
import 'text_theme.dart';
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
  final now = data.colors.strong;
  return now == data.colors ? data : data.copyWith(colors: now);
}

/// [text] with the inks of [was] turned into those of [now]; a colour the app
/// set stays.
OneTextTheme oneRecolored(OneTextTheme text, OneColors was, OneColors now) {
  Color? ink(Color? color) => color == was.inkMuted
      ? now.inkMuted
      : color == was.ink
      ? now.ink
      : color;
  return text.recolored(ink);
}
