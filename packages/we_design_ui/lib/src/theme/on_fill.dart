import 'package:flutter/painting.dart';

import 'colors.dart';
import 'text_theme.dart';
import 'theme.dart';

// Not exported.

/// [text] with the colours of [now] instead of those of [was]. Other colours
/// stay.
WeTextTheme weRecolored(WeTextTheme text, WeColors was, WeColors now) {
  TextStyle inked(TextStyle style) => switch (style.color) {
    final own when own == was.inkMuted => style.copyWith(color: now.inkMuted),
    final own when own == was.ink => style.copyWith(color: now.ink),
    _ => style,
  };
  return text.map(inked);
}

/// [data] for components on a background in [fill] with text in [ink], such as
/// in a toast.
WeThemeData weOnFill(WeThemeData data, Color fill, Color ink) {
  final was = data.colors;
  final dark = fill.computeLuminance() < 0.3;
  final own = dark == was.isDark
      ? was
      : dark
      ? WeColors.dark
      : WeColors.light;
  Color part(double share) => ink.withValues(alpha: ink.a * share);
  final colors = own.copyWith(
    page: fill,
    bar: fill,
    card: fill,
    ink: ink,
    inkHalf: ink,
    inkMuted: part(0.7),
    inkFaint: part(0.5),
    inkOff: part(0.3),
    line: part(0.16),
    fill: part(0.16),
    link: ink,
    accent: was.accent,
    onAccent: was.onAccent,
  );
  return data.copyWith(colors: colors);
}
