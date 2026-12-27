// The keys a chart's series and a meter's parts are drawn as.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cap.dart';
import '../theme.dart';

/// The series' printing colours in order, each the colourway's own and clear
/// on the well: the accent's text, the legends' ink, then the muted ink and the
/// two signal inks.
List<Color> keycapSeriesInks(KeycapColors c) => [
  c.accentText,
  c.text,
  c.textMuted,
  c.success,
  c.dangerText,
];

/// The cap a series' marks are moulded in: the first series an accent key, the
/// rest (or a series given its own colour) moulded in their ink (the legends'
/// ink a black key in light mode and a white one in dark mode), each clear on
/// the well.
KeycapCapColors keycapSeriesCap(KeycapColors c, int index, Color? given) {
  if (given == null && index == 0) return c.accent;
  final inks = keycapSeriesInks(c);
  final at = index % inks.length;
  // Plastic in the muted ink takes a step to the case, or it looks like the
  // legends' own beside it.
  final ink =
      given ?? (at == 2 ? Color.lerp(inks[at], c.background, .4)! : inks[at]);
  return KeycapCapColors.moulded(ink, legend: c.background, shade: c.shadow);
}

/// A key of [cap] in [theme]: at rest, or latched part way down when it is
/// the point read out, lit from under by the theme's backlight.
KeycapCapDecoration keycapSeriesFace(
  KeycapThemeData theme,
  KeycapCapColors cap, {
  required bool picked,
}) {
  final face = keycapKeyDecoration(
    theme,
    KeycapKind.accent,
    const {},
    latched: picked,
    corner: RawCorner.extraSmall,
  );
  return face.copyWith(
    top: cap.top,
    wall: cap.wall,
    front: cap.front,
    back: cap.back,
    // The key read out is lit from under in its own plastic's light, in light
    // mode as in dark mode; the rest stand unlit.
    backlight: picked
        ? keycapSeriesGlow(cap)
        : face.backlight.withValues(alpha: 0),
    glow: KeycapGlow.halo,
  );
}

/// The light a key of [cap] spills round its foot when it is read out.
Color keycapSeriesGlow(KeycapCapColors cap) => cap.top.withValues(alpha: 0.7);
