/// What Gloss's gauge, heatmap and scatter share: the amber of a reading, the
/// well a chart lies in and the smoke capsule of a readout.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';
import 'corners.dart';
import 'menu_parts.dart';

/// The amber of a reading a step from where it is best, in light and dark mode:
/// a status, so a brand's own jade leaves it as it is.
Color glossChartAmber(GlossColors c) => c.brightness == Brightness.light
    ? const Color(0xFFE09A22)
    : const Color(0xFFEDB04A);

/// The shallow well a chart lies in; while the keyboard is on the chart the
/// jade light glows up from its foot, as the keys' row does, and no edge
/// lights.
GlossSurfaceDecoration glossChartTray(
  GlossThemeData theme,
  Set<WidgetState> states,
) {
  final c = theme.colors;
  final tray = GlossSurfaceDecoration.well(
    c,
    radius: glossCorner(theme, RawCorner.medium),
  ).copyWith(lift: -0.55);
  return states.contains(WidgetState.focused)
      ? tray.copyWith(glow: glossKeyedGlow(c))
      : tray;
}

/// A readout's capsule: the tooltip's dark tinted gel, its text white.
GlossSurfaceDecoration glossReadoutSmoke(GlossThemeData theme) {
  final light = theme.colors.brightness == Brightness.light;
  return GlossSurfaceDecoration(
    top: light ? const Color(0xF2505A64) : const Color(0xF25E6872),
    middle: light ? const Color(0xF2363E46) : const Color(0xF2434B53),
    bottom: light ? const Color(0xF22B3238) : const Color(0xF2383F46),
    edge: light ? const Color(0xFF1C2227) : const Color(0xFF15191D),
    glow: const Color(0x33FFFFFF),
    foreground: const Color(0xFFF7F9FA),
    lens: 0.6,
    lift: 0.6,
    radius: glossCorner(theme, RawCorner.small, 10),
  );
}
