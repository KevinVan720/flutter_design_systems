import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'ink.dart';

/// Draws boxes, circles, lines, and the shadows outside and inside a box, as Streamline's components draw them, in the
/// painter of a [StreamlinePaint]. On the web everything drawn with it uses one shader, which those components have
/// already prepared.
///
/// ```dart
/// class SignalLamp extends CustomPainter {
///   const SignalLamp(this.color);
///
///   final Color color;
///
///   @override
///   void paint(Canvas canvas, Size size) {
///     final lamp = RRect.fromRectAndRadius(
///       Offset.zero & size,
///       Radius.circular(size.shortestSide / 2),
///     );
///     StreamlineCanvas(canvas)
///       ..shadow(lamp, BoxShadow(color: color, blurRadius: 8))
///       ..box(
///         lamp,
///         gradient: RadialGradient(
///           center: const Alignment(-.3, -.4),
///           radius: .95,
///           colors: [Color.lerp(color, const Color(0xFFFFFFFF), .5)!, color],
///         ),
///       );
///   }
///
///   @override
///   bool shouldRepaint(SignalLamp old) => old.color != color;
/// }
/// ```
///
/// A [LinearGradient] or [RadialGradient] may have up to eight colours, and no [Gradient.transform], no focal point and
/// no [TileMode] but [TileMode.clamp]. Any other gradient, such as a [SweepGradient], looks as it does in Flutter but
/// needs a shader of its own on the web; so does everything in a painter outside a [StreamlinePaint]. Text and other
/// paths go on the [Canvas] itself.
///
/// {@category Display}
class StreamlineCanvas {
  /// Draws on [canvas], in order with what is drawn on it directly.
  const StreamlineCanvas(Canvas canvas) : _canvas = canvas;

  final Canvas _canvas;

  /// Draws [box] filled with [color] or [gradient], or its outline [stroke] wide, half of it on each side of the edge.
  /// Only what is inside [within] shows.
  ///
  /// The gradient is laid out on the box, as in a [BoxDecoration].
  void box(
    RRect box, {
    Color? color,
    Gradient? gradient,
    double? stroke,
    RRect? within,
  }) {
    assert(
      (color == null) != (gradient == null),
      'Give a color or a gradient.',
    );
    final ink = gradient == null
        ? Ink(color!)
        : _inkOf(gradient, box.outerRect);
    if (ink != null) {
      return _canvas.rrect(box, ink, stroke: stroke, within: within);
    }
    final paint = Paint()..shader = gradient!.createShader(box.outerRect);
    if (stroke != null) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
    }
    _canvas.save();
    if (within != null) _canvas.clipRRect(within);
    _canvas
      ..drawRRect(box, paint)
      ..restore();
  }

  /// Draws a circle of [radius] round [center]; the rest is as in [box].
  void circle(
    Offset center,
    double radius, {
    Color? color,
    Gradient? gradient,
    double? stroke,
    RRect? within,
  }) => box(
    RRect.fromRectAndRadius(
      Rect.fromCircle(center: center, radius: radius),
      Radius.circular(radius),
    ),
    color: color,
    gradient: gradient,
    stroke: stroke,
    within: within,
  );

  /// Draws a straight line of [color] from [from] to [to], [width] wide and with the ends of [cap].
  void line(
    Offset from,
    Offset to, {
    required Color color,
    required double width,
    StrokeCap cap = StrokeCap.butt,
  }) {
    final way = to - from, half = width / 2;
    final past = cap == StrokeCap.butt ? 0.0 : half;
    _canvas
      ..save()
      ..translate(from.dx, from.dy)
      ..rotate(way.direction);
    box(
      RRect.fromLTRBR(
        -past,
        -half,
        way.distance + past,
        half,
        cap == StrokeCap.round ? Radius.circular(half) : Radius.zero,
      ),
      color: color,
    );
    _canvas.restore();
  }

  /// Draws the [shadow] that [box] casts. It covers the area under the box too, so draw it before the box.
  void shadow(RRect box, BoxShadow shadow) {
    final cast = box.shift(shadow.offset).inflate(shadow.spreadRadius);
    if (shadow.blurStyle != BlurStyle.normal) {
      _canvas.drawRRect(cast, shadow.toPaint());
    } else if (shadow.blurRadius <= 0) {
      _canvas.rrect(cast, Ink(shadow.color));
    } else {
      _canvas.blurred(Outline.round(cast), shadow.blurSigma, shadow.color);
    }
  }

  /// Draws a shadow inside [box], along its edges, as if the box were a hole. Draw it after the box.
  void shade(RRect box, BoxShadow shadow) => _canvas.recess(
    box,
    box.shift(shadow.offset).deflate(shadow.spreadRadius),
    // A shade is never quite hard.
    math.max(shadow.blurSigma, 0.1),
    shadow.color,
  );
}

// [gradient] on [box], or null where the program can't draw it.
Ink? _inkOf(Gradient gradient, Rect box) {
  final Gradient(:colors, :stops, :transform) = gradient;
  if (transform != null || colors.length > 8) return null;
  return switch (gradient) {
    LinearGradient(:final begin, :final end, tileMode: TileMode.clamp) =>
      Ink.along(
        begin.resolve(null).withinRect(box),
        end.resolve(null).withinRect(box),
        colors,
        stops,
      ),
    RadialGradient(
      :final center,
      :final radius,
      focal: null,
      tileMode: TileMode.clamp,
    ) =>
      Ink.round(
        center.resolve(null).withinRect(box),
        Size.square(radius * box.shortestSide),
        colors,
        stops,
      ),
    _ => null,
  };
}
