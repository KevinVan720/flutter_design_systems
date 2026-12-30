/// The outlines a frame draws, as boxes with corners. Internal to ui_core_test's
/// checks; not exported.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// A closed outline that was drawn: its box on the screen, and how round each of
/// its corners is, from the top left round to the bottom left.
///
/// A corner is measured where the diagonal meets the outline, and given as the
/// radius of the round corner that meets it there. So a cut or a smooth corner is
/// told by the same figure as a round one.
class DrawnShape {
  /// An outline round [box] with [corners].
  const DrawnShape(
    this.box,
    this.corners, {
    required this.isLine,
    this.covers = 0,
    this.cuts = const [],
    this.isSoft = false,
  });

  /// Its box, in the screen's logical pixels.
  final Rect box;

  /// How round its corners are.
  final List<double> corners;

  /// Whether it is a line round the box, and not a fill.
  final bool isLine;

  /// How far an opaque line reaches to either side of the outline; 0 for a fill
  /// and for a line one sees through.
  final double covers;

  /// Whether its edge is blurred: a shadow or a glow.
  final bool isSoft;

  /// The outlines that cut it, and its own where one of them took its place.
  final List<DrawnShape> cuts;

  /// How far it is drawn out of a corner of [panel], which it lies in: 0 where
  /// it stays inside, or is cut to the panel's shape.
  double outOf(DrawnShape panel) {
    var out = 0.0;
    for (var i = 0; i < 4; i++) {
      out = math.max(
        out,
        [
          _past(panel, i),
          for (final cut in cuts) cut._past(panel, i),
        ].reduce(math.min),
      );
    }
    return out;
  }

  // How far its corner [i] lies past the one of [panel].
  double _past(DrawnShape panel, int i) {
    final atLeft = i == 0 || i == 3, atTop = i < 2;
    final round = panel.corners[i], own = corners[i];
    // From the middle of the panel's corner to the middle of its own.
    final x =
        round -
        own -
        (atLeft ? box.left - panel.box.left : panel.box.right - box.right);
    final y =
        round -
        own -
        (atTop ? box.top - panel.box.top : panel.box.bottom - box.bottom);
    return x <= 0 || y <= 0 ? 0 : math.sqrt(x * x + y * y) + own - round;
  }

  /// Whether [other]'s box lies in its own.
  bool holds(DrawnShape other) =>
      _ShapeCanvas._holds(box.inflate(0.6), other.box);

  /// How far [other]'s sides lie outside its own, where it is the same all round;
  /// null where it isn't.
  double? outsideOf(DrawnShape other) {
    final by = box.left - other.box.left;
    bool same(double at) => (at - by).abs() < 0.6;
    return same(box.top - other.box.top) &&
            same(other.box.right - box.right) &&
            same(other.box.bottom - box.bottom)
        ? by
        : null;
  }

  /// Whether [other] is the same outline.
  bool isLike(DrawnShape other) {
    if (isLine != other.isLine) return false;
    bool near(double a, double b) => (a - b).abs() < 0.25;
    if (!near(box.left, other.box.left) ||
        !near(box.top, other.box.top) ||
        !near(box.right, other.box.right) ||
        !near(box.bottom, other.box.bottom)) {
      return false;
    }
    for (var i = 0; i < 4; i++) {
      if (!near(corners[i], other.corners[i])) return false;
    }
    return true;
  }
}

/// The fills in [now] that weren't there [before] and are drawn out of a corner of
/// the panel they lie in, and how far: the light of a row past the round corner of
/// its list.
List<(DrawnShape, double)> drawnPastCorners(
  List<DrawnShape> before,
  List<DrawnShape> now,
) => [
  for (final fill in now)
    if (!fill.isLine && !fill.isSoft && !before.any(fill.isLike))
      if (_panelRound(fill, before) case final panel?)
        if (fill.outOf(panel) case final out when out > 0.8) (fill, out),
];

// The smallest fill that [fill] lies in.
DrawnShape? _panelRound(DrawnShape fill, List<DrawnShape> all) {
  double size(DrawnShape of) => of.box.width * of.box.height;
  DrawnShape? round;
  for (final shape in all) {
    if (shape.isLine || shape.isSoft || !shape.holds(fill)) continue;
    if (round == null || size(shape) <= size(round)) round = shape;
  }
  // One that goes round it at one distance is its own ground, not a panel.
  return round?.outsideOf(fill) == null ? round : null;
}

/// Draws a frame of [tester]'s screen, and gives the closed outlines in it.
Future<List<DrawnShape>> drawnShapes(WidgetTester tester) async {
  final view = tester.binding.renderViews.first;
  final canvas = _ShapeCanvas();
  // Within a frame, as a part may ask for the frame's time while it paints.
  tester.binding.addPostFrameCallback((_) {
    final context = _ShapeContext(canvas);
    view.visitChildren((child) => context.paintChild(child, Offset.zero));
  });
  tester.binding.scheduleFrame();
  await tester.pump();
  return canvas.found;
}

// Paints on the canvas alone. It gives each render object the layer back that it
// has, so that the frame on the screen stays as it is.
class _ShapeContext extends TestRecordingPaintingContext {
  _ShapeContext(super.canvas);

  // A layer made for this painting alone, as a text field makes two for its
  // handles, goes with it: nothing else holds it.
  @override
  void pushLayer(
    Layer childLayer,
    PaintingContextCallback painter,
    Offset offset, {
    Rect? childPaintBounds,
  }) {
    final held = LayerHandle<Layer>(childLayer);
    super.pushLayer(
      childLayer,
      painter,
      offset,
      childPaintBounds: childPaintBounds,
    );
    held.layer = null;
  }

  @override
  ClipRectLayer? pushClipRect(
    bool needsCompositing,
    Offset offset,
    Rect clipRect,
    PaintingContextCallback painter, {
    Clip clipBehavior = Clip.hardEdge,
    ClipRectLayer? oldLayer,
  }) {
    super.pushClipRect(
      needsCompositing,
      offset,
      clipRect,
      painter,
      clipBehavior: clipBehavior,
    );
    return oldLayer;
  }

  @override
  ClipRRectLayer? pushClipRRect(
    bool needsCompositing,
    Offset offset,
    Rect bounds,
    RRect clipRRect,
    PaintingContextCallback painter, {
    Clip clipBehavior = Clip.antiAlias,
    ClipRRectLayer? oldLayer,
  }) {
    super.pushClipRRect(
      needsCompositing,
      offset,
      bounds,
      clipRRect,
      painter,
      clipBehavior: clipBehavior,
    );
    return oldLayer;
  }

  @override
  ClipRSuperellipseLayer? pushClipRSuperellipse(
    bool needsCompositing,
    Offset offset,
    Rect bounds,
    ui.RSuperellipse clipRSuperellipse,
    PaintingContextCallback painter, {
    Clip clipBehavior = Clip.antiAlias,
    ClipRSuperellipseLayer? oldLayer,
  }) {
    super.pushClipRSuperellipse(
      needsCompositing,
      offset,
      bounds,
      clipRSuperellipse,
      painter,
      clipBehavior: clipBehavior,
    );
    return oldLayer;
  }

  @override
  ClipPathLayer? pushClipPath(
    bool needsCompositing,
    Offset offset,
    Rect bounds,
    Path clipPath,
    PaintingContextCallback painter, {
    Clip clipBehavior = Clip.antiAlias,
    ClipPathLayer? oldLayer,
  }) {
    super.pushClipPath(
      needsCompositing,
      offset,
      bounds,
      clipPath,
      painter,
      clipBehavior: clipBehavior,
    );
    return oldLayer;
  }

  @override
  TransformLayer? pushTransform(
    bool needsCompositing,
    Offset offset,
    Matrix4 transform,
    PaintingContextCallback painter, {
    TransformLayer? oldLayer,
  }) {
    canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..transform(transform.storage)
      ..translate(-offset.dx, -offset.dy);
    painter(this, offset);
    canvas.restore();
    return oldLayer;
  }

  @override
  OpacityLayer pushOpacity(
    Offset offset,
    int alpha,
    PaintingContextCallback painter, {
    OpacityLayer? oldLayer,
  }) {
    if (alpha > 0) painter(this, offset);
    return oldLayer ?? OpacityLayer(alpha: alpha, offset: offset);
  }

  @override
  ColorFilterLayer pushColorFilter(
    Offset offset,
    ColorFilter colorFilter,
    PaintingContextCallback painter, {
    ColorFilterLayer? oldLayer,
  }) {
    painter(this, offset);
    return oldLayer ?? ColorFilterLayer(colorFilter: colorFilter);
  }
}

class _ShapeCanvas implements Canvas {
  final found = <DrawnShape>[];
  final _kept = <(Matrix4, List<DrawnShape>)>[];
  var _at = Matrix4.identity();

  // The outlines that cut what is drawn now, the outermost first.
  var _cuts = const <DrawnShape>[];

  // Shorter than this it is a dot, a glyph or a rule.
  static const double _least = 10;

  void _add(Rect rect, List<double> corners, Paint paint) {
    if (paint.color.a < 0.02 && paint.shader == null) return;
    final isLine = paint.style == PaintingStyle.stroke;
    var shape = _placed(
      rect,
      corners,
      isLine: isLine,
      covers: isLine && paint.color.a > 0.98 ? paint.strokeWidth / 2 : 0,
      isSoft: paint.maskFilter != null,
    );
    if (shape == null) return;
    // A fill has the corners of what cuts it.
    if (!shape.isLine) {
      for (final cut in _cuts) {
        if (!_holds(shape!.box.inflate(0.6), cut.box)) continue;
        final own = shape;
        final same = own.outsideOf(cut)?.abs() ?? 1;
        shape = DrawnShape(
          cut.box,
          [
            for (final (i, corner) in cut.corners.indexed)
              same < 0.6 ? math.max(corner, own.corners[i]) : corner,
          ],
          isLine: false,
          cuts: [...own.cuts, own],
          isSoft: own.isSoft,
        );
      }
    }
    found.add(shape!);
  }

  DrawnShape? _placed(
    Rect rect,
    List<double> corners, {
    bool isLine = false,
    double covers = 0,
    bool isSoft = false,
  }) {
    if (!rect.isFinite || rect.shortestSide < _least) return null;
    final box = MatrixUtils.transformRect(_at, rect);
    final scale = box.width / rect.width;
    if ((box.height / rect.height - scale).abs() > 0.01) return null;
    final half = box.shortestSide / 2;
    return DrawnShape(
      box,
      [for (final corner in corners) math.min(corner * scale, half)],
      isLine: isLine,
      covers: covers * scale,
      cuts: _cuts,
      isSoft: isSoft,
    );
  }

  void _cut(Rect rect, List<double>? corners) {
    if (corners == null) return;
    if (_placed(rect, corners) case final cut?) _cuts = [..._cuts, cut];
  }

  static bool _holds(Rect all, Rect part) =>
      all.left <= part.left &&
      all.top <= part.top &&
      all.right >= part.right &&
      all.bottom >= part.bottom;

  static List<double> _cornersOf(RRect r) => [
    r.tlRadiusX,
    r.trRadiusX,
    r.brRadiusX,
    r.blRadiusX,
  ];

  void _addRRect(RRect r, Paint paint) =>
      _add(r.outerRect, _cornersOf(r), paint);

  void _addPath(Path path, Paint paint) {
    if (_roundOf(path) case final corners?) {
      _add(path.getBounds(), corners, paint);
    }
  }

  // How far along the diagonal from each corner of its box [path] begins, as the
  // radius that begins there: a quarter circle leaves 1 − √½ of its radius out.
  static List<double>? _roundOf(Path path) {
    final box = path.getBounds();
    if (!box.isFinite || box.shortestSide < _least) return null;
    const step = 0.125;
    double? round(Offset corner, double right, double down) {
      bool holds(double i) =>
          path.contains(corner + Offset(right * i, down * i));
      for (var i = step; i < box.shortestSide / 2; i += step) {
        if (!holds(i)) continue;
        var (out, inside) = (i - step, i);
        for (var half = 0; half < 4; half++) {
          final middle = (out + inside) / 2;
          holds(middle) ? inside = middle : out = middle;
        }
        return out / (1 - math.sqrt1_2);
      }
      return null;
    }

    // Several figures in one path, or a figure that isn't a box, have a side
    // whose middle is empty.
    for (final middle in [
      box.topCenter + const Offset(0, 1),
      box.bottomCenter + const Offset(0, -1),
      box.centerLeft + const Offset(1, 0),
      box.centerRight + const Offset(-1, 0),
    ]) {
      if (!path.contains(middle)) return null;
    }
    final corners = [
      round(box.topLeft, 1, 1),
      round(box.topRight, -1, 1),
      round(box.bottomRight, -1, -1),
      round(box.bottomLeft, 1, -1),
    ];
    return corners.contains(null) ? null : corners.cast();
  }

  @override
  void save() => _kept.add((_at.clone(), _cuts));
  @override
  void saveLayer(Rect? bounds, Paint paint) => save();
  @override
  void restore() {
    final (at, cuts) = _kept.removeLast();
    _at = at;
    _cuts = cuts;
  }

  @override
  int getSaveCount() => _kept.length + 1;
  @override
  void restoreToCount(int count) {
    while (_kept.length >= math.max(1, count)) {
      restore();
    }
  }

  @override
  void translate(double dx, double dy) => _at.translateByDouble(dx, dy, 0, 1);
  @override
  void scale(double sx, [double? sy]) => _at.scaleByDouble(sx, sy ?? sx, 1, 1);
  @override
  void rotate(double radians) => _at.rotateZ(radians);
  @override
  void transform(Float64List matrix4) =>
      _at.multiply(Matrix4.fromFloat64List(matrix4));
  @override
  Float64List getTransform() => _at.storage;
  @override
  Rect getLocalClipBounds() => Rect.largest;
  @override
  Rect getDestinationClipBounds() => Rect.largest;

  @override
  void clipRect(
    Rect rect, {
    ui.ClipOp clipOp = ui.ClipOp.intersect,
    bool doAntiAlias = true,
  }) {
    if (clipOp == ui.ClipOp.intersect) _cut(rect, const [0, 0, 0, 0]);
  }

  @override
  void clipRRect(RRect rrect, {bool doAntiAlias = true}) =>
      _cut(rrect.outerRect, _cornersOf(rrect));
  @override
  void clipRSuperellipse(ui.RSuperellipse shape, {bool doAntiAlias = true}) =>
      clipPath(Path()..addRSuperellipse(shape));
  @override
  void clipPath(Path path, {bool doAntiAlias = true}) =>
      _cut(path.getBounds(), _roundOf(path));

  @override
  void drawRect(Rect rect, Paint paint) =>
      _add(rect, const [0, 0, 0, 0], paint);
  @override
  void drawRRect(RRect rrect, Paint paint) => _addRRect(rrect, paint);
  @override
  void drawRSuperellipse(ui.RSuperellipse shape, Paint paint) =>
      _addPath(Path()..addRSuperellipse(shape), paint);
  @override
  void drawCircle(Offset c, double radius, Paint paint) => _add(
    Rect.fromCircle(center: c, radius: radius),
    List.filled(4, radius),
    paint,
  );
  @override
  void drawPath(Path path, Paint paint) => _addPath(path, paint);

  // A frame: a line along its middle, as thick as its sides.
  @override
  void drawDRRect(RRect outer, RRect inner, Paint paint) {
    double middle(double a, double b) => (a + b) / 2;
    final line = RRect.fromLTRBAndCorners(
      middle(outer.left, inner.left),
      middle(outer.top, inner.top),
      middle(outer.right, inner.right),
      middle(outer.bottom, inner.bottom),
      topLeft: Radius.circular(middle(outer.tlRadiusX, inner.tlRadiusX)),
      topRight: Radius.circular(middle(outer.trRadiusX, inner.trRadiusX)),
      bottomRight: Radius.circular(middle(outer.brRadiusX, inner.brRadiusX)),
      bottomLeft: Radius.circular(middle(outer.blRadiusX, inner.blRadiusX)),
    );
    _addRRect(
      line,
      Paint()
        ..color = paint.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = inner.left - outer.left,
    );
  }

  @override
  void noSuchMethod(Invocation invocation) {}
}
