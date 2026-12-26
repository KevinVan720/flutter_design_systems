import 'package:flutter/painting.dart';

import 'shape.dart';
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
  final was = data.colors;
  final colors = was.strong;
  if (colors == was) return data;
  TextStyle inked(TextStyle style) => style.color == was.inkMuted
      ? style.copyWith(color: colors.inkMuted)
      : style;
  return data.copyWith(colors: colors, textTheme: data.textTheme.map(inked));
}
