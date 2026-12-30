import 'package:flutter/painting.dart';

import 'colors.dart';
import 'text_theme.dart';
import 'theme.dart';

// Not exported.

final Expando<OneThemeData> _strong = Expando<OneThemeData>();

/// The theme [data] for the system setting for more contrast.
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

/// A copy of [text] with the colours of [was] replaced by those of [now].
OneTextTheme oneRecolored(OneTextTheme text, OneColors was, OneColors now) {
  Color? ink(Color? color) => color == was.inkMuted
      ? now.inkMuted
      : color == was.ink
      ? now.ink
      : color;
  return text.recolored(ink);
}
