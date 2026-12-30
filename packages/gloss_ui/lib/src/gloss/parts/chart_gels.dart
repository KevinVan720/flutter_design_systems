/// What the gauge, heatmap and scatter chart share.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';
import 'corners.dart';
import 'menu_parts.dart';

/// Amber, for a value one zone away from good.
Color glossChartAmber(GlossColors c) => c.brightness == Brightness.light
    ? const Color(0xFFE09A22)
    : const Color(0xFFEDB04A);

/// The recessed background of a chart, lit from below while the keyboard is on
/// it.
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

/// The dark background of a readout, as the tooltip's.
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
