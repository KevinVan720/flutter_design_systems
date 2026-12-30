// The keys a chart's series and a meter's parts are drawn as.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cap.dart';
import '../theme.dart';

/// The colours for the values of a chart, in order.
List<Color> keycapSeriesInks(KeycapColors c) => [
  c.accentText,
  c.text,
  c.textMuted,
  c.success,
  c.dangerText,
];

/// The colours of a bar or a point of the values number [index]: those of the
/// main button for the first, and [given] or one of [keycapSeriesInks] for the
/// others.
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

/// How a bar or a point in [cap] looks. A [picked] one is lower and shines.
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

/// The light round a picked bar or point in [cap].
Color keycapSeriesGlow(KeycapCapColors cap) => cap.top.withValues(alpha: 0.7);
