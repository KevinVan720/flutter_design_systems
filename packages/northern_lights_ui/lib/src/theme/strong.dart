import 'package:flutter/painting.dart';

import 'text_theme.dart';
import 'theme.dart';

// Not exported.

final Expando<AuroraThemeData> _strong = Expando<AuroraThemeData>();

/// [data] for someone who asks their system for more contrast: its colours are
/// [AuroraColors.strong] and its words follow them. Asked for one it gave, it
/// gives that one back.
AuroraThemeData auroraStrong(AuroraThemeData data) {
  final known = _strong[data];
  if (known != null) return known;
  final strong = _stronger(data);
  _strong[strong] = strong;
  return _strong[data] = strong;
}

AuroraThemeData _stronger(AuroraThemeData data) {
  final was = data.colors;
  final colors = was.strong;
  if (colors == was) return data;
  TextStyle inked(TextStyle style) => style.color == was.inkMuted
      ? style.copyWith(color: colors.inkMuted)
      : style.color == was.inkFaint
      ? style.copyWith(color: colors.inkFaint)
      : style;
  final type = data.textTheme;
  return data.copyWith(
    colors: colors,
    textTheme: AuroraTextTheme(
      typeface: type.typeface,
      display: inked(type.display),
      headline: inked(type.headline),
      title: inked(type.title),
      heading: inked(type.heading),
      body: inked(type.body),
      bodyStrong: inked(type.bodyStrong),
      reading: inked(type.reading),
      secondary: inked(type.secondary),
      label: inked(type.label),
      caption: inked(type.caption),
    ),
  );
}
