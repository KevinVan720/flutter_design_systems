import 'package:flutter/painting.dart';

import 'colors.dart';
import 'theme.dart';

// Not exported.

/// The theme [data] for what is on something filled with [fill], such as a
/// chosen row, whose text has the colour [ink].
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
  return data.copyWith(colors: colors);
}
