// Neumorphism's drawing helpers. Angles are degrees clockwise from 12 o'clock, as on a dial. Gradients and shadows take the
// CSS's own numbers, so a part reads as its CSS description does: a CSS blur B is a Gaussian of sigma B / 2.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawGradient;

import '../shapes.dart';
import '../theme.dart';

/// The point on a circle at [deg], clockwise from the top.
Offset neumorphicDialPoint(double cx, double cy, double r, double deg) {
  final a = deg * math.pi / 180;
  return Offset(cx + r * math.sin(a), cy - r * math.cos(a));
}

/// Draws an arc from [d0] to [d1], clockwise from the top. A path with an arc in it would be slower on the web.
void neumorphicDialArc(
  Canvas canvas,
  Offset center,
  double r,
  double d0,
  double d1,
  Paint paint,
) => canvas.drawArc(
  Rect.fromCircle(center: center, radius: r),
  (d0 - 90) * math.pi / 180,
  (d1 - d0) * math.pi / 180,
  false,
  paint,
);

/// A linear gradient over [box] in the direction [deg]: 0 is up and 90 is to the right, as in CSS.
ui.Shader neumorphicLinearGradient(
  Rect box,
  double deg,
  List<Color> colors, [
  List<double>? stops,
]) {
  final a = deg * math.pi / 180;
  final dx = math.sin(a), dy = -math.cos(a);
  final half = (box.width * dx.abs() + box.height * dy.abs()) / 2;
  final mid = box.center;
  return RawGradient.linear(
    mid - Offset(dx * half, dy * half),
    mid + Offset(dx * half, dy * half),
    colors,
    stops,
  );
}

/// A round gradient from the point at [x] and [y], given from 0 to 1 of [box], to the corner that is furthest away.
ui.Shader neumorphicRadialGradient(
  Rect box,
  double x,
  double y,
  List<Color> colors, [
  List<double>? stops,
]) {
  final c = Offset(box.left + x * box.width, box.top + y * box.height);
  final far = [
    box.topLeft,
    box.topRight,
    box.bottomLeft,
    box.bottomRight,
  ].map((o) => (o - c).distance).reduce(math.max);
  return RawGradient.radial(c, far, colors, stops);
}

/// A paint for a line, with round corners and, with [round], round ends.
Paint neumorphicStrokePaint(Color color, double width, {bool round = true}) =>
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
      ..strokeJoin = StrokeJoin.round
      ..color = color
      ..isAntiAlias = true;

/// A paint that fills with [color].
Paint neumorphicFillPaint(Color color) => Paint()
  ..style = PaintingStyle.fill
  ..color = color
  ..isAntiAlias = true;

/// A path of straight lines through [pts]. With [close] it goes back to the first one.
Path neumorphicPolyPath(Iterable<Offset> pts, {bool close = true}) {
  final p = Path();
  var first = true;
  for (final o in pts) {
    first ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    first = false;
  }
  if (close) p.close();
  return p;
}

/// The [path] as dashes that are [on] long and [off] apart.
Path neumorphicDashed(Path path, double on, double off) {
  final out = Path();
  for (final m in path.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      out.addPath(m.extractPath(d, math.min(d + on, m.length)), Offset.zero);
      d += on + off;
    }
  }
  return out;
}

/// A smooth curve through [pts] that never goes higher or lower than they do.
Path neumorphicMonotonePath(List<Offset> pts) {
  final p = Path();
  if (pts.isEmpty) return p;
  p.moveTo(pts.first.dx, pts.first.dy);
  final n = pts.length;
  if (n < 3) {
    for (final o in pts.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    return p;
  }
  final d = [
    for (var i = 0; i < n - 1; i++)
      (pts[i + 1].dy - pts[i].dy) / math.max(pts[i + 1].dx - pts[i].dx, .0001),
  ];
  final m = List<double>.filled(n, 0);
  m[0] = d.first;
  m[n - 1] = d.last;
  for (var i = 1; i < n - 1; i++) {
    m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2;
  }
  for (var i = 0; i < n - 1; i++) {
    if (d[i] == 0) {
      m[i] = m[i + 1] = 0;
      continue;
    }
    final a = m[i] / d[i], b = m[i + 1] / d[i];
    final s = a * a + b * b;
    if (s > 9) {
      final t = 3 / math.sqrt(s);
      m[i] = t * a * d[i];
      m[i + 1] = t * b * d[i];
    }
  }
  for (var i = 0; i < n - 1; i++) {
    final h = pts[i + 1].dx - pts[i].dx;
    p.cubicTo(
      pts[i].dx + h / 3,
      pts[i].dy + m[i] * h / 3,
      pts[i + 1].dx - h / 3,
      pts[i + 1].dy - m[i + 1] * h / 3,
      pts[i + 1].dx,
      pts[i + 1].dy,
    );
  }
  return p;
}

/// The shape for a text: a [shape] with round ends becomes a rounded rectangle if the text needs more than one line.
OutlinedBorder? neumorphicInlineRoleShape(
  BuildContext context, {
  required OutlinedBorder? shape,
  required String text,
  required TextStyle textStyle,
  required double width,
  required EdgeInsets padding,
  double beside = 0,
}) {
  if (shape is! NeumorphicStadiumBorder || !width.isFinite) return shape;
  final measure = TextPainter(
    text: TextSpan(text: text, style: textStyle),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final needed =
      measure.width +
      padding.horizontal +
      beside +
      shape.dimensions.resolve(Directionality.of(context)).horizontal;
  final wraps = measure.computeLineMetrics().length > 1 || needed > width;
  measure.dispose();
  return wraps ? const NeumorphicRoundedBorder() : shape;
}

/// The [padding] without the space that the corners, [cut], already take at the top and the bottom.
EdgeInsets neumorphicClearOfCut(EdgeInsets padding, EdgeInsets cut) =>
    EdgeInsets.fromLTRB(
      padding.left,
      math.max(0.0, padding.top - cut.top),
      padding.right,
      math.max(0.0, padding.bottom - cut.bottom),
    );

/// The rounded corner at [b], between [a] and [c]: where its curve begins, its middle, where it ends, and its radius.
({Offset start, Offset mid, Offset end, double radius}) neumorphicCorner(
  Offset a,
  Offset b,
  Offset c,
) {
  final u = (a - b) / (a - b).distance, v = (c - b) / (c - b).distance;
  final half = math.acos((u.dx * v.dx + u.dy * v.dy).clamp(-1.0, 1.0)) / 2;
  final reach = math.min(
    NeumorphicRadii.least / math.tan(half),
    math.min((a - b).distance, (c - b).distance) / 2,
  );
  final radius = reach * math.tan(half);
  final w = (u + v) / (u + v).distance;
  final centre = b + w * (radius / math.sin(half));
  return (
    start: b + u * reach,
    mid: centre - w * radius,
    end: b + v * reach,
    radius: radius,
  );
}

/// A path through [pts] with rounded corners. With [close] it goes back to the first one.
Path neumorphicRoundedPath(List<Offset> pts, {bool close = true}) {
  final n = pts.length;
  final path = Path();
  for (var i = 0; i < n; i++) {
    final b = pts[i];
    if (!close && (i == 0 || i == n - 1)) {
      if (i == 0) {
        path.moveTo(b.dx, b.dy);
      } else {
        path.lineTo(b.dx, b.dy);
      }
      continue;
    }
    final a = pts[(i - 1 + n) % n], c = pts[(i + 1) % n];
    final round = neumorphicCorner(a, b, c);
    if (i == 0) {
      path.moveTo(round.start.dx, round.start.dy);
    } else {
      path.lineTo(round.start.dx, round.start.dy);
    }
    // Travelling a, b, c: a turn to the right is clockwise on the screen.
    final u = a - b, v = c - b;
    path.arcToPoint(
      round.end,
      radius: Radius.circular(round.radius),
      clockwise: u.dx * v.dy - u.dy * v.dx < 0,
    );
  }
  if (close) path.close();
  return path;
}

/// A clip that cuts only along one axis, so that shadows stay whole along the other.
class NeumorphicOneAxisClipper extends CustomClipper<Rect> {
  /// Cuts at the ends of [axis].
  const NeumorphicOneAxisClipper(this.axis);

  /// The axis along which it cuts.
  final Axis axis;

  @override
  Rect getClip(Size size) => switch (axis) {
    Axis.horizontal => Rect.fromLTRB(
      0,
      -size.height,
      size.width,
      2 * size.height,
    ),
    Axis.vertical => Rect.fromLTRB(-size.width, 0, 2 * size.width, size.height),
  };

  // What a reader of the paint clip (semantics, ui_core's clipped-shadow check) sees: the clip itself, not the box.
  @override
  Rect getApproximateClipRect(Size size) => getClip(size);

  @override
  bool shouldReclip(NeumorphicOneAxisClipper oldClipper) =>
      oldClipper.axis != axis;
}

/// A round distance between the lines of a chart, at least [raw]: 1, 2, 2.5 or 5 times a power of ten.
double neumorphicRoundStep(double raw) {
  if (!raw.isFinite || raw <= 0) return 1;
  final power = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  final f = raw / power;
  final nice = f <= 1
      ? 1.0
      : f <= 2
      ? 2.0
      : f <= 2.5
      ? 2.5
      : f <= 5
      ? 5.0
      : 10.0;
  return nice * power;
}
