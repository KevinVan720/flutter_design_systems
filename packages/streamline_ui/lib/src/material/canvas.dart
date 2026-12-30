import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'ink.dart';

/// What a painter in a [StreamlinePaint] draws a part's body with: boxes,
/// circles and lines in a colour or a gradient, the shadow a box casts and the
/// shade inside one. On the web all of it is one program, the one Streamline's
/// own parts are drawn with.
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
/// It reads a [LinearGradient] and a [RadialGradient] of up to eight colours,
/// without a [Gradient.transform], a focal point or a [TileMode] other than
/// [TileMode.clamp]. Anything else, a [SweepGradient] say, is painted as Flutter
/// paints it, and looks the same: on the web it only takes a program of its own.
/// So does all of it in a painter that is not in a [StreamlinePaint]. A free path
/// and words go on the [Canvas] itself.
///
/// {@category Display}
class StreamlineCanvas {
  /// Draws on [canvas], in its turn with what is drawn there directly.
  const StreamlineCanvas(Canvas canvas) : _canvas = canvas;

  final Canvas _canvas;

  /// [box] filled with [color] or [gradient], or its outline [stroke] wide, half
  /// of that on each side of its edge. Only what lies inside [within] shows.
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

  /// A circle of [radius] round [center], as [box].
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

  /// A straight line of [color] from [from] to [to], [width] wide, its ends as
  /// [cap] says.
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

  /// The [shadow] that [box] casts. It lies under all of the box, so draw it
  /// before the box.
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

  /// The shade that falls into [box] from its edges, as if it were cut out of
  /// what is round it: all of the box but where [shadow] would lie, turned
  /// inside out. Draw it after the box.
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
