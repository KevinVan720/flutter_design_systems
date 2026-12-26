import 'package:flutter/painting.dart';

import 'colors.dart';
import 'text_theme.dart';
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
  final now = data.colors.strong;
  if (now == data.colors) return data;
  return data.copyWith(
    colors: now,
    textTheme: hyperRecolored(data.textTheme, data.colors, now),
  );
}

/// [text] with the inks of [was] turned into those of [now]; a colour the app
/// set stays.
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
