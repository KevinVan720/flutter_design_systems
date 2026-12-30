
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawGradient, paintSoftShadow;

import '../chrome_metrics.dart';
import '../theme.dart';

/// Three soft patches of colour at the top of a page: lilac at the left, rose
/// in the middle and peach further down at the right. [FrostedScaffold] has
/// them on every page. They take no presses, and a screen reader doesn't read
/// them.
///
/// ```dart
/// FrostedLightField()
/// ```
class FrostedLightField extends StatelessWidget {
  /// The patches of colour for a page.
  const FrostedLightField({this.top = 0, super.key});

  /// How much further up than the page they reach, as for the status bar.
  final double top;

  /// The height of the area with the patches, with [top].
  static double heightIn(BuildContext context, {double top = 0}) =>
      top +
      (FrostedBreakpoints.isWide(context)
          ? FrostedChromeMetrics.lightFieldWide
          : FrostedChromeMetrics.lightField);

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final wide = FrostedBreakpoints.isWide(context);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.fromHeight(heightIn(context, top: top)),
            painter: FrostedLightPainter(
              lights: t.lights,
              wide: wide,
              top: top,
              textDirection:
                  Directionality.maybeOf(context) ?? TextDirection.ltr,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('top', top, defaultValue: 0));
  }
}

/// The place, the size and the strength of one patch of colour.
@immutable
class FrostedLightGlow {
  /// A patch of colour with its values.
  const FrostedLightGlow({
    required this.diameter,
    required this.x,
    required this.y,
    required this.opacity,
    this.fromEnd = false,
  });

  /// Its width.
  final double diameter;

  /// Its centre from the start of the page, or from the end with [fromEnd].
  final double x;

  /// Its centre from the top.
  final double y;

  /// Its opacity.
  final double opacity;

  /// Whether [x] is counted from the end.
  final bool fromEnd;
}

/// Draws the three patches of colour, of [phone] or of [desktop], each blurred.
/// The last quarter of the area fades out, so that no edge can be seen at the
/// bottom.
class FrostedLightPainter extends CustomPainter {
  /// Draws the patches of [lights].
  const FrostedLightPainter({
    required this.lights,
    required this.wide,
    this.top = 0,
    this.textDirection = TextDirection.ltr,
  });

  /// The colours.
  final FrostedLights lights;

  /// Whether to draw those of a desktop.
  final bool wide;

  /// Where the area begins, from the top.
  final double top;

  /// The reading direction; from right to left the patches are mirrored.
  final TextDirection textDirection;

  /// Those of a phone.
  static const List<FrostedLightGlow> phone = [
    FrostedLightGlow(diameter: 260, x: -90, y: 60, opacity: 0.85),
    FrostedLightGlow(diameter: 240, x: 170, y: -40, opacity: 0.78),
    FrostedLightGlow(
      diameter: 200,
      x: -20,
      y: 250,
      opacity: 0.75,
      fromEnd: true,
    ),
  ];

  /// Those of a desktop.
  static const List<FrostedLightGlow> desktop = [
    FrostedLightGlow(diameter: 480, x: 250, y: 140, opacity: 0.85),
    FrostedLightGlow(diameter: 400, x: 700, y: 40, opacity: 0.78),
    FrostedLightGlow(
      diameter: 360,
      x: 40,
      y: 120,
      opacity: 0.75,
      fromEnd: true,
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final washes = wide ? desktop : phone;
    final colors = [lights.lilac, lights.rose, lights.peach];
    final blur = wide
        ? FrostedChromeMetrics.lightBlurWide
        : FrostedChromeMetrics.lightBlur;
    final field = Offset.zero & size;
    canvas.saveLayer(field, Paint());
    for (final (i, w) in washes.indexed) {
      final fromRight = w.fromEnd != (textDirection == TextDirection.rtl);
      final left = fromRight ? size.width - w.x - w.diameter : w.x;
      final rect = Rect.fromLTWH(left, top + w.y, w.diameter, w.diameter);
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(rect, w.diameter / 2, w.diameter / 2),
        color: colors[i].withValues(
          alpha: colors[i].a * w.opacity * lights.strength,
        ),
        sigma: blur,
      );
    }
    const keep = Color(0xFFFFFFFF), gone = Color(0x00FFFFFF);
    canvas.drawRect(
      field,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = RawGradient.linear(
          field.topCenter,
          field.bottomCenter,
          const [keep, keep, gone],
          const [0, 0.75, 1],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(FrostedLightPainter old) =>
      old.lights != lights ||
      old.wide != wide ||
      old.top != top ||
      old.textDirection != textDirection;
}
