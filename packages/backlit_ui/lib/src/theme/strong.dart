import 'package:flutter/painting.dart';

import 'text_theme.dart';
import 'theme.dart';

// Not exported.

final Expando<BacklitThemeData> _strong = Expando<BacklitThemeData>();

/// [data] for someone who asks their system for more contrast: its colours are
/// [BacklitColors.strong] and its words follow them.
BacklitThemeData backlitStrong(BacklitThemeData data) =>
    _strong[data] ??= _stronger(data);

BacklitThemeData _stronger(BacklitThemeData data) {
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
    textTheme: BacklitTextTheme(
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
