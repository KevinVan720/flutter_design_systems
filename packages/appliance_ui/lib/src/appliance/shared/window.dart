/// A readout window as the theme's [ApplianceThemeData.display] makes it.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../finish.dart';
import '../material.dart';
import '../theme.dart';

/// [well], a readout window's surface, as the theme's display kind has it: an
/// LCD's and a VFD's sunk in the panel under their glass, an e-text colour's nearly
/// flush (no glass to sink).
ApplianceSurfaceDecoration applianceWindowDecoration(
  ApplianceThemeData theme,
  ApplianceSurfaceDecoration well,
) => theme.display == ApplianceDisplayKind.eInk
    ? well.copyWith(lift: well.lift * 0.35)
    : well;

/// [child], a readout window's figures, as the theme's display kind has
/// them: a VFD's glow in the display's figure colour
/// ([ApplianceColors.onDisplay]); an LCD's and an e-text colour's flat.
Widget applianceWindowFigures(ApplianceThemeData theme, Widget child) {
  if (theme.display != ApplianceDisplayKind.vfd) return child;
  final glow = theme.colors.onDisplay;
  return DefaultTextStyle.merge(
    style: TextStyle(
      shadows: [
        Shadow(color: glow.withValues(alpha: 0.7), blurRadius: 4),
        Shadow(color: glow.withValues(alpha: 0.35), blurRadius: 12),
      ],
    ),
    child: child,
  );
}

/// [child] behind a readout window's glass: the display's well, sunk in the
/// panel (or nearly flush, for e-text), its figures as the display kind has
/// them, and, while [focused], the window's focus backlight at its rim.
Widget applianceGlass(
  ApplianceThemeData theme, {
  required Widget child,
  bool focused = false,
  EdgeInsetsGeometry padding = EdgeInsets.zero,
}) {
  final c = theme.colors;
  return ApplianceSurface(
    decoration: applianceWindowDecoration(
      theme,
      ApplianceSurfaceDecoration.well(
        c,
        fill: c.display,
        radius: theme.radiusWell,
      ).copyWith(focus: focused ? c.focus : c.focus.withValues(alpha: 0)),
    ),
    child: applianceWindowFigures(
      theme,
      Padding(padding: padding, child: child),
    ),
  );
}

/// The display's faint words (a scale, a caption): [strength] on the
/// glass, stronger on a pale LCD, where dark figures fade faster.
Color applianceDisplayFaint(ApplianceColors c, double strength) =>
    c.onDisplay.withValues(
      alpha: c.display.computeLuminance() > 0.4
          ? (strength > 0.76 ? strength : 0.76)
          : strength,
    );

/// A recessed slot on the display's glass, that a lit segment fills.
Color applianceDisplaySlot(ApplianceColors c) =>
    Color.lerp(c.display, c.onDisplay, 0.08)!;

/// The display's inks, in order: its own ink ([ApplianceColors.onDisplay])
/// first, the ready lamp's colour ([ApplianceColors.ready]) second, then the
/// ink and the lamp a step softer. The signal ([ApplianceColors.displaySignal])
/// is no series' colour: it lights only the reading picked (and an app's
/// today), as a monitor lights the one figure it shows.
List<Color> applianceTraces(ApplianceColors c) {
  final soft = c.display.computeLuminance() > 0.4 ? 0.34 : 0.3;
  // A softer ink still reads 3:1 on the glass, as a chart's marks must.
  Color softer(Color ink) => RawPalette.readableTone(
    Color.lerp(ink, c.display, soft)!,
    on: [c.display],
    ratio: 3,
  );
  return [c.onDisplay, c.ready, softer(c.onDisplay), softer(c.ready)];
}
