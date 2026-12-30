import 'package:flutter/painting.dart';

import 'colors.dart';
import 'text_theme.dart';
import 'theme.dart';

// Not exported.

final Expando<HyperThemeData> _strong = Expando<HyperThemeData>();

/// The theme [data] for the system setting for more contrast.
HyperThemeData hyperStrong(HyperThemeData data) {
  final known = _strong[data];
  if (known != null) return known;
  final strong = _stronger(data);
  _strong[strong] = strong;
  return _strong[data] = strong;
}

HyperThemeData _stronger(HyperThemeData data) {
  final now = data.colors.strong;
  return now == data.colors ? data : data.copyWith(colors: now);
}

/// A copy of [text] with the colours of [was] replaced by those of [now].
HyperTextTheme hyperRecolored(
  HyperTextTheme text,
  HyperColors was,
  HyperColors now,
) {
  Color? ink(Color? color) => color == was.ink
      ? now.ink
      : color == was.inkMuted
      ? now.inkMuted
      : color == was.inkFaint
      ? now.inkFaint
      : color == was.label
      ? now.label
      : color;
  return text.recolored(ink);
}
