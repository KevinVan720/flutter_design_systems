import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';
import 'paint.dart';
import 'spring.dart';
import 'style_slots.dart';

/// The sizes of a slider.
abstract final class CivicSliderMetrics {
  /// The height of a slider.
  static const double strip = 48;

  /// The height of the track.
  static const double track = 12;

  /// The size of the handle.
  static const Size thumb = Size(28, 40);
}

/// The size of the handle, from the style [so] when it sets one.
Size civicSliderThumbSize(RawStyleOf so) =>
    civicAskedSize(so, CivicSliderMetrics.thumb);

/// The height of the track for a handle of size [thumb].
double civicSliderTrack(Size thumb) => thumb == CivicSliderMetrics.thumb
    ? CivicSliderMetrics.track
    : CivicSliderMetrics.track * thumb.height / CivicSliderMetrics.thumb.height;

/// The handle of a slider.
class CivicSliderThumb extends StatelessWidget {
  /// A handle in [states].
  const CivicSliderThumb({
    super.key,
    required this.states,
    this.styles = const [],
  });

  /// The states to show.
  final Set<WidgetState> states;

  /// The styles, the first one wins.
  final List<RawStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf(styles, states);
    final disabled = states.contains(WidgetState.disabled);
    final fill = disabled ? t.disabledFill : (so.backgroundColor ?? t.action);
    final edge = disabled ? t.rule : (so.sideColor ?? t.actionEdge);
    final hovered = !disabled && states.contains(WidgetState.hovered);
    final pressed = !disabled && states.contains(WidgetState.pressed);
    final focused = states.contains(WidgetState.focused);
    final depth = so.depth ?? CivicMetrics.bar;
    final shape = civicShape(t, so, RawCorner.small);
    return CivicSpringValue(
      value: hovered || pressed ? 1 : 0,
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, hover, _) => CivicSpringValue(
        value: pressed ? 1 : 0,
        role: CivicMotionRole.press,
        builder: (context, press, _) => CivicSpringValue(
          value: focused ? 1 : 0,
          role: CivicMotionRole.focus,
          effects: true,
          builder: (context, focus, _) {
            final over = t.isDark
                ? Color.lerp(fill, const Color(0xFFFFFFFF), 0.25)!
                : Color.lerp(fill, const Color(0xFF000000), 0.35)!;
            return civicCast(
              so.shadows,
              shape,
              CustomPaint(
                size: civicSliderThumbSize(so),
                painter: CivicSurfacePainter(
                  fill: disabled ? fill : Color.lerp(fill, over, hover)!,
                  edgeColor: edge,
                  edgeHeight: depth,
                  press: press,
                  focus: focus,
                  focusColor: t.focus,
                  barColor: t.focusBar,
                  side: civicSignalSide(t, so) ?? so.side,
                  shape: shape,
                  textDirection: Directionality.of(context),
                ),
                // Two grip lines, so the face reads as something to hold.
                foregroundPainter: _Grip(
                  color: Color.lerp(
                    disabled ? t.textDisabled : t.onAction,
                    t.onFocus,
                    focus,
                  )!,
                  sink: depth * press,
                  depth: depth,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Grip extends CustomPainter {
  _Grip({required this.color, required this.sink, required this.depth});

  final Color color;
  final double sink;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final face = size.height - depth;
    final mid = sink + face / 2;
    final paint = Paint()..color = color;
    for (final dx in [-3.0, 3.0]) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(size.width / 2 + dx, mid),
          width: 2,
          height: face * 0.4,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Grip old) =>
      old.color != color || old.sink != sink || old.depth != depth;
}

/// Paints the track of a slider.
class CivicTrackPainter extends CustomPainter {
  /// A track.
  CivicTrackPainter({
    required this.from,
    required this.to,
    required this.inset,
    required this.rtl,
    required this.well,
    required this.edge,
    required this.fill,
    this.overhang = 0,
    this.stateSide,
    this.ticks = 0,
    this.tick,
    this.height = CivicSliderMetrics.track,
  });

  /// The border for an error or for something disabled.
  final BorderSide? stateSide;

  /// The height.
  final double height;

  /// Where the filled part starts, from 0 to 1.
  final double from;

  /// Where the filled part ends, from 0 to 1.
  final double to;

  /// The space at both ends.
  final double inset;

  /// Whether it runs from right to left.
  final bool rtl;

  /// How much longer it is painted at each end.
  final double overhang;

  /// The colour of the empty part.
  final Color well;

  /// The colour of the border.
  final Color edge;

  /// The colour of the filled part.
  final Color fill;

  /// How many steps there are; marks are shown for 2 to 20.
  final int ticks;

  /// The colour of the marks.
  final Color? tick;

  @override
  void paint(Canvas canvas, Size size) {
    final h = height;
    final top = (size.height - h) / 2;
    final rect = Rect.fromLTWH(-overhang, top, size.width + 2 * overhang, h);
    canvas.drawRect(rect, Paint()..color = well);
    final span = size.width - 2 * inset;
    double x(double f) =>
        rtl ? size.width - inset - f * span : inset + f * span;
    // A slider's fill runs from the track's start edge; a range's between
    // its thumbs.
    final start = from == 0 ? (rtl ? rect.right : rect.left) : x(from);
    final end = x(to);
    canvas.drawRect(
      Rect.fromLTRB(math.min(start, end), top, math.max(start, end), top + h),
      Paint()..color = fill,
    );
    final width = stateSide?.width ?? CivicMetrics.edge;
    if (stateSide?.style != BorderStyle.none) {
      canvas.drawRect(
        rect.deflate(width / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = stateSide?.color ?? edge,
      );
    }
    final tick = this.tick;
    if (tick != null && ticks >= 2 && ticks <= 20) {
      final paint = Paint()..color = tick;
      for (var i = 0; i <= ticks; i++) {
        final cx = x(i / ticks);
        canvas.drawRect(Rect.fromLTWH(cx - 1, top + h + 4, 2, 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(CivicTrackPainter old) =>
      old.from != from ||
      old.to != to ||
      old.inset != inset ||
      old.overhang != overhang ||
      old.height != height ||
      old.rtl != rtl ||
      old.well != well ||
      old.edge != edge ||
      old.stateSide != stateSide ||
      old.fill != fill ||
      old.ticks != ticks ||
      old.tick != tick;
}
