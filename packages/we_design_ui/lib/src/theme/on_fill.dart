import 'package:flutter/painting.dart';

import 'colors.dart';
import 'theme.dart';

// Not exported.

/// [data] with [colors], and its words in their tones where they were in those
/// of the old ones.
WeThemeData weRecolored(WeThemeData data, WeColors colors) {
  final was = data.colors;
  if (colors == was) return data;
  TextStyle inked(TextStyle style) => switch (style.color) {
    final own when own == was.inkMuted => style.copyWith(
      color: colors.inkMuted,
    ),
    final own when own == was.ink => style.copyWith(color: colors.ink),
    _ => style,
  };
  return data.copyWith(colors: colors, textTheme: data.textTheme.map(inked));
}

/// [data] for what stands on a piece filled with [fill] whose words are in
/// [ink], such as a dark toast: words, icons, buttons and lines in tones
/// between the two.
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
  return weRecolored(data, colors);
}
