/// The light of a component with the keyboard focus: below a raised button,
/// inside a text field or a display, or as a small light beside a component
/// without a surface.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show paintSoftShadow, RawLinearGradient, RawRadialGradient;

import '../material.dart';
import '../theme.dart';

/// How far the light of a focused button goes below it.
const double applianceLeakReach = 8;

/// The blur of that light.
const double applianceLeakBlur = 3;

/// The height of the light at the bottom of a focused field or display.
const double applianceBacklightReach = 6;

/// The strength of the light over the whole field or display.
const double applianceBacklightWash = 0.12;

/// The diameter of the small light beside a component without a surface.
const double applianceFocusLampSize = 8;

/// The space between that light and the component.
const double applianceFocusLampGap = 3;

/// Draws the light below and beside the raised surface [r]. Draw it before the
/// surface.
void paintApplianceLeak(Canvas canvas, RRect r, Color light) {
  if (light.a <= 0) return;
  final under = RRect.fromLTRBAndCorners(
    r.left - 1.5,
    r.top + r.height * 0.35,
    r.right + 1.5,
    r.bottom + applianceLeakReach,
    topLeft: r.tlRadius,
    topRight: r.trRadius,
    bottomLeft: r.blRadius + const Radius.circular(2),
    bottomRight: r.brRadius + const Radius.circular(2),
  );
  // The glow on the housing, and the light from the gap along the foot.
  final slit = Rect.fromLTRB(
    r.left + r.blRadiusX * 0.5,
    r.bottom - 2,
    r.right - r.brRadiusX * 0.5,
    r.bottom + 6,
  );
  paintSoftShadow(
    canvas,
    under,
    color: light.withValues(alpha: light.a * 0.95),
    sigma: applianceLeakBlur,
  );
  paintSoftShadow(
    canvas,
    RRect.fromRectAndRadius(slit, const Radius.circular(2.5)),
    color: light,
    sigma: 0.8,
  );
}

/// Draws the light of [paintApplianceLeak] for any [shape].
void paintApplianceLeakShape(
  Canvas canvas,
  ShapeBorder shape,
  Rect rect,
  Color light,
  TextDirection textDirection,
) {
  if (light.a <= 0) return;
  final b = shape.getOuterPath(rect, textDirection: textDirection).getBounds();
  canvas
    ..save()
    ..clipRect(
      Rect.fromLTRB(b.left - 12, b.center.dy, b.right + 12, b.bottom + 16),
    );
  paintSoftShadow(
    canvas,
    RRect.fromRectXY(rect, 0, 0),
    color: light.withValues(alpha: light.a * 0.95),
    sigma: applianceLeakBlur,
    offset: const Offset(0, applianceLeakReach - 2),
    shape: shape,
    textDirection: textDirection,
  );
  canvas.restore();
}

/// Draws the light inside [outline]: faint over the whole, and stronger at the
/// bottom.
void paintApplianceBacklightPath(
  Canvas canvas,
  Path outline,
  Rect bounds,
  Color light, {
  double wash = applianceBacklightWash,
}) {
  if (light.a <= 0) return;
  final reach = math.min(applianceBacklightReach * 2, bounds.height * 0.6);
  canvas
    ..save()
    ..clipPath(outline)
    ..drawRect(bounds, Paint()..color = light.withValues(alpha: light.a * wash))
    ..drawRect(
      Rect.fromLTRB(
        bounds.left,
        bounds.bottom - reach,
        bounds.right,
        bounds.bottom,
      ),
      Paint()
        ..shader =
            RawLinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                light.withValues(alpha: light.a * 0.9),
                light.withValues(alpha: light.a * 0.55),
                light.withValues(alpha: 0),
              ],
              stops: const [0, 0.4, 1],
            ).createShader(
              Rect.fromLTRB(
                bounds.left,
                bounds.bottom - reach,
                bounds.right,
                bounds.bottom,
              ),
            ),
    )
    ..restore();
}

/// [paintApplianceBacklightPath] for a rounded rectangle.
void paintApplianceBacklight(
  Canvas canvas,
  RRect r,
  Color light, {
  double wash = applianceBacklightWash,
}) => paintApplianceBacklightPath(
  canvas,
  Path()..addRRect(r),
  r.outerRect,
  light,
  wash: wash,
);

/// Where the small light stands for the component in [rect]: in a corner, at
/// the start of a row, or below a short text.
Offset applianceFocusLampAt(Rect rect, TextDirection direction) {
  const half = applianceFocusLampSize / 2;
  final ltr = direction == TextDirection.ltr;
  if (rect.height > 64) {
    const inset = 10 + half;
    return Offset(
      ltr ? rect.left + inset : rect.right - inset,
      rect.top + inset,
    );
  }
  if (rect.width >= rect.height * 4 && rect.width >= 120) {
    final inset = math.min(rect.height / 2, 6.0);
    return Offset(ltr ? rect.left + inset : rect.right - inset, rect.center.dy);
  }
  // A key-sized part holds its lamp in its own face, under its legend.
  if (rect.height >= 30) {
    return Offset(rect.center.dx, rect.bottom - applianceFocusLampGap - half);
  }
  return Offset(rect.center.dx, rect.bottom + applianceFocusLampGap + half);
}

/// Draws the small light at [centre].
void paintApplianceFocusLamp(Canvas canvas, Offset centre, Color light) {
  if (light.a <= 0) return;
  const r = applianceFocusLampSize / 2;
  paintSoftShadow(
    canvas,
    RRect.fromRectXY(
      Rect.fromCircle(center: centre, radius: r + 3),
      r + 3,
      r + 3,
    ),
    color: light.withValues(alpha: light.a * 0.75),
    sigma: 3,
  );
  canvas.drawCircle(
    centre,
    r,
    Paint()
      ..shader = RawRadialGradient(
        colors: [
          Color.lerp(
            light,
            const Color(0xFFFFFFFF),
            0.55,
          )!.withValues(alpha: light.a),
          light,
        ],
      ).createShader(Rect.fromCircle(center: centre, radius: r)),
  );
}

/// How [ApplianceBacklit] shows the keyboard focus.
enum ApplianceBacklitForm {
  /// As a light inside, for a field or a display.
  window,

  /// As a small light before the component.
  lamp,

  /// As a glow round the component, when it is a light itself.
  bloom,
}

/// Shows a light for the keyboard focus on [child] while [lit], for a component
/// without a surface.
class ApplianceBacklit extends StatelessWidget {
  /// [child] with a light in the way of [form].
  const ApplianceBacklit({
    super.key,
    required this.lit,
    required this.child,
    this.form = ApplianceBacklitForm.window,
    this.radius = 0,
  });

  /// Whether the light is on.
  final bool lit;

  /// The way the light shows.
  final ApplianceBacklitForm form;

  /// The corner radius of the light inside.
  final double radius;

  /// The component.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = ApplianceTheme.of(context).colors;
    // A lamp lights in the theme's lamp colour; a window's backlight is the
    // lamp's light warmed through its glass.
    final light = form == ApplianceBacklitForm.window
        ? applianceFocusLight(c.focus, c.surface, bottom: c.surface)
        : c.signal;
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: lit ? 1 : 0),
      duration: const Duration(milliseconds: 120),
      builder: (context, t, child) => CustomPaint(
        painter: form == ApplianceBacklitForm.window
            ? null
            : _Light(
                light.withValues(alpha: light.a * t),
                form,
                radius,
                direction,
              ),
        foregroundPainter: form == ApplianceBacklitForm.window
            ? _Light(
                light.withValues(alpha: light.a * t),
                form,
                radius,
                direction,
              )
            : null,
        child: child,
      ),
      child: child,
    );
  }
}

class _Light extends CustomPainter {
  const _Light(this.light, this.form, this.radius, this.direction);

  final Color light;
  final ApplianceBacklitForm form;
  final double radius;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    switch (form) {
      case ApplianceBacklitForm.window:
        paintApplianceBacklight(
          canvas,
          RRect.fromRectAndRadius(rect, Radius.circular(radius)),
          light,
        );
      case ApplianceBacklitForm.lamp:
        // Just before the part, on its centre line.
        const out = applianceFocusLampGap + applianceFocusLampSize / 2;
        paintApplianceFocusLamp(
          canvas,
          Offset(
            direction == TextDirection.ltr ? -out : size.width + out,
            size.height / 2,
          ),
          light,
        );
      case ApplianceBacklitForm.bloom:
        if (light.a <= 0) return;
        final reach = size.shortestSide / 2 + 4;
        canvas.drawCircle(
          rect.center,
          reach,
          Paint()
            ..shader =
                RawRadialGradient(
                  colors: [
                    light.withValues(alpha: light.a * 0.8),
                    light.withValues(alpha: light.a * 0.45),
                    light.withValues(alpha: 0),
                  ],
                  stops: const [0.2, 0.55, 1],
                ).createShader(
                  Rect.fromCircle(
                    center: rect.center,
                    radius: size.shortestSide / 2,
                  ),
                ),
        );
    }
  }

  @override
  bool shouldRepaint(_Light old) =>
      old.light != light ||
      old.form != form ||
      old.radius != radius ||
      old.direction != direction;
}
