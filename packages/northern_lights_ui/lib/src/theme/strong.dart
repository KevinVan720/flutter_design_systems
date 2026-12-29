import 'package:flutter/painting.dart';

import 'colors.dart';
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
  final now = data.colors.strong;
  return now == data.colors ? data : data.copyWith(colors: now);
}

/// [text] with the inks of [was] turned into those of [now]; a colour the app
/// set stays.
AuroraTextTheme auroraRecolored(
  AuroraTextTheme text,
  AuroraColors was,
  AuroraColors now,
) {
  TextStyle inked(TextStyle style) => switch (style.color) {
    final own when own == was.inkMuted => style.copyWith(color: now.inkMuted),
    final own when own == was.inkFaint => style.copyWith(color: now.inkFaint),
    final own when own == was.ink => style.copyWith(color: now.ink),
    _ => style,
  };
  return AuroraTextTheme(
    typeface: text.typeface,
    display: inked(text.display),
    headline: inked(text.headline),
    title: inked(text.title),
    heading: inked(text.heading),
    body: inked(text.body),
    bodyStrong: inked(text.bodyStrong),
    reading: inked(text.reading),
    secondary: inked(text.secondary),
    label: inked(text.label),
    caption: inked(text.caption),
  );
}
