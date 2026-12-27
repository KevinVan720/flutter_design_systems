import 'package:flutter/painting.dart';

import 'colors.dart';
import 'theme.dart';

// Not exported.

/// [data] for what stands on a piece filled with [fill] whose words are in
/// [ink], such as the chosen row of a list: words, icons, buttons, badges and
/// switches in tones between the two.
NothingThemeData nothingOnFill(NothingThemeData data, Color fill, Color ink) {
  final was = data.colors;
  final dark = fill.computeLuminance() < 0.3;
  final own = dark == was.isDark
      ? was
      : dark
      ? NothingColors.dark
      : NothingColors.light;
  Color tone(double share) => Color.lerp(fill, ink, share)!;
  final colors = own.copyWith(
    page: fill,
    card: fill,
    disc: tone(0.2),
    line: tone(0.2),
    rim: tone(0.34),
    ink: ink,
    inkMuted: ink.withValues(alpha: 0.76 * ink.a),
    inkFaint: tone(0.5),
    main: ink,
    onMain: fill,
    pick: ink,
    onPick: fill,
    plate: ink,
    onPlate: fill,
    accent: was.accent,
    onAccent: was.onAccent,
    track: tone(0.4),
    trackOn: ink,
    knob: fill,
    knobOn: fill,
    dotOff: tone(0.26),
    bar: ink,
    tick: tone(0.5),
  );
  TextStyle inked(TextStyle style) => style.color == was.inkMuted
      ? style.copyWith(color: colors.inkMuted)
      : style.color == was.ink
      ? style.copyWith(color: ink)
      : style;
  return data.copyWith(colors: colors, textTheme: data.textTheme.map(inked));
}
