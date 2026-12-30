/// Colours for things that stand side by side, as in a chart.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';

/// Five colours for series: the accent colour, then four turned from it round
/// the colour circle.
List<Color> glossGels(GlossColors c) {
  final jade = HSLColor.fromColor(c.jade);
  // The turned gels as bright as a gel reads on the panel: mid-tone in light
  // mode, lifted in dark mode.
  final light = c.brightness == Brightness.light ? .48 : .62;
  // Each reads 3:1 on the well it stands in, as a chart's marks must.
  return [
    c.jade,
    for (final turn in const [48.0, -120.0, 120.0, 180.0])
      RawPalette.readableTone(
        jade
            .withHue((jade.hue + turn) % 360)
            .withSaturation(jade.saturation.clamp(.5, .75))
            .withLightness(light)
            .toColor(),
        on: [c.well],
        ratio: 3,
      ),
  ];
}

/// [given], or the colour of the [i]th thing.
Color glossGelAt(GlossColors c, Color? given, int i) =>
    given ?? glossGels(c)[i % glossGels(c).length];

/// A glossy surface in [color].
GlossSurfaceDecoration glossGelOf(Color color, {double? radius}) {
  final hsl = HSLColor.fromColor(color);
  Color by(double d) =>
      hsl.withLightness((hsl.lightness + d).clamp(0.0, 1.0)).toColor();
  return GlossSurfaceDecoration(
    top: by(0.16),
    middle: color,
    bottom: by(-0.06),
    edge: by(-0.22),
    glow: by(0.3).withValues(alpha: 0.45),
    foreground: const Color(0xFFFFFFFF),
    lens: 0.7,
    lift: 0.4,
    radius: radius,
  );
}
