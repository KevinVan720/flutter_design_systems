// A chart's relief: a groove pressed into the well and a mark raised out of it, the light from the top start as on
// every surface of the look. The marks stay flat ink: only their edges catch the light or fall in shadow.
import 'dart:math' as math;
import 'dart:ui';

import '../theme.dart';
import 'inner_shade.dart';

/// Draws [shape] as pressed in. If it is flat or has no [relief], it is only a light tint.
void neumorphicChartGroove(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  bool flat = false,
  bool rtl = false,
  double relief = 1,
}) {
  if (flat || relief <= 0) {
    canvas.drawPath(shape, Paint()..color = c.quiet.withValues(alpha: .3));
    return;
  }
  final side = rtl ? -1.0 : 1.0;
  void inside(Offset by, Color color) => neumorphicPaintInside(
    canvas,
    shape,
    by,
    color.withValues(alpha: math.min(1, color.a * relief)),
    blur: 1.6,
    pad: 12,
  );
  canvas
    ..save()
    ..clipPath(shape);
  inside(Offset(1.5 * side, 1.5), c.shadowInset);
  inside(Offset(-1.5 * side, -1.5), c.innerHighlight);
  canvas.restore();
}

/// Draws [shape] in [ink] as raised. With [lifted], for a picked mark, it is raised further, and with [risen], for the
/// keyboard focus, further still.
void neumorphicChartRaised(
  Canvas canvas,
  Path shape,
  Color ink,
  NeumorphicColors c, {
  bool lifted = false,
  bool risen = false,
  bool flat = false,
  bool rtl = false,
  double relief = 1,
}) {
  if (!flat && relief > 0) {
    final side = rtl ? -1.0 : 1.0;
    final d = risen
        ? 4.0
        : lifted
        ? 2.5
        : 1.25;
    final blur = MaskFilter.blur(
      BlurStyle.normal,
      risen
          ? 2.5
          : lifted
          ? 3.5
          : 1.75,
    );
    canvas
      ..drawPath(
        shape.shift(Offset(d * side, d)),
        Paint()
          ..color = c.shadow.withValues(alpha: math.min(1, c.shadow.a * relief))
          ..maskFilter = blur,
      )
      ..drawPath(
        shape.shift(Offset(-d * side, -d)),
        Paint()
          ..color = c.highlight.withValues(
            alpha: math.min(1, c.highlight.a * relief),
          )
          ..maskFilter = blur,
      );
  }
  canvas.drawPath(shape, Paint()..color = ink);
}

/// The lightness, from 0 to 100, of a colour with [luminance].
double neumorphicLightness(double luminance) => luminance > 216 / 24389
    ? 116 * math.pow(luminance, 1 / 3).toDouble() - 16
    : luminance * 24389 / 27;

/// The colour [ink], made lighter or darker until its lightness is [lightness].
Color neumorphicAtLightness(Color ink, double lightness) {
  final target = lightness > 8
      ? math.pow((lightness + 16) / 116, 3).toDouble()
      : lightness * 27 / 24389;
  final lighter = target > ink.computeLuminance();
  final end = lighter ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  var low = 0.0, high = 1.0;
  for (var i = 0; i < 28; i++) {
    final middle = (low + high) / 2;
    final color = Color.lerp(ink, end, middle)!;
    if ((color.computeLuminance() < target) == lighter) {
      low = middle;
    } else {
      high = middle;
    }
  }
  return Color.lerp(ink, end, (low + high) / 2)!;
}

/// The colour [ink] for a picked mark: a step further from the background.
Color neumorphicPickedInk(NeumorphicColors c, Color ink) =>
    neumorphicAtLightness(
      ink,
      (neumorphicLightness(ink.computeLuminance()) + (c.dark ? 12 : -12)).clamp(
        0.0,
        100.0,
      ),
    );
