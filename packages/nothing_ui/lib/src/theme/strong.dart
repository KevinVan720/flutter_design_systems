import 'package:flutter/painting.dart';

import 'colors.dart';
import 'shape.dart';
import 'text_theme.dart';
import 'theme.dart';

// Not exported.

final Expando<NothingThemeData> _compact = Expando<NothingThemeData>();
final Expando<NothingThemeData> _strong = Expando<NothingThemeData>();

/// [data] with the sizes of [density] in its words. Asked for one it gave, it
/// gives that one back.
NothingThemeData nothingAt(NothingThemeData data, NothingDensity density) {
  if (density == NothingDensity.comfortable) return data;
  final known = _compact[data];
  if (known != null) return known;
  final small = data.copyWith(
    density: density,
    textTheme: data.textTheme.compact,
  );
  _compact[small] = small;
  return _compact[data] = small;
}

/// [data] for someone who asks their system for more contrast: its colours are
/// [NothingColors.strong] and its words follow them. Asked for one it gave, it
/// gives that one back.
NothingThemeData nothingStrong(NothingThemeData data) {
  final known = _strong[data];
  if (known != null) return known;
  final strong = _stronger(data);
  _strong[strong] = strong;
  return _strong[data] = strong;
}

NothingThemeData _stronger(NothingThemeData data) {
  final now = data.colors.strong;
  return now == data.colors ? data : data.copyWith(colors: now);
}

/// [text] with the inks of [was] turned into those of [now]; a colour the app
/// set stays.
NothingTextTheme nothingRecolored(
  NothingTextTheme text,
  NothingColors was,
  NothingColors now,
) {
  TextStyle inked(TextStyle style) => switch (style.color) {
    final own when own == was.inkMuted => style.copyWith(color: now.inkMuted),
    final own when own == was.ink => style.copyWith(color: now.ink),
    _ => style,
  };
  return text.map(inked);
}
