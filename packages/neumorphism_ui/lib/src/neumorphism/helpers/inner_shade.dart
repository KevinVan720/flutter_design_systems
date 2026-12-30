// The light and the shade inside a sunken shape. Each is a colour everywhere outside the shape moved a little, its edge
// soft, on a canvas clipped to the shape.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'kept_shades.dart';

import 'package:ui_core/ui_core.dart'
    show RawCornerBorder, paintInnerShadow, paintSoftShadow;

// The round box an outline was made from: a path does not say what was put into it.
final _boxes = Expando<RRect>('the round box of an outline');

// And the shape on its box, for an outline that is none.
final _shapes = Expando<(ShapeBorder, Rect, TextDirection?)>(
  'the shape of an outline',
);

/// The outline of [box], which [neumorphicPaintInside] can draw without a blur. Don't add anything to the path.
Path neumorphicRound(RRect box) {
  final path = Path()..addRRect(box);
  _boxes[path] = box;
  return path;
}

/// The outline of an oval in [box].
Path neumorphicOval(Rect box) {
  final path = Path()..addOval(box);
  if ((box.width - box.height).abs() < .01) {
    _boxes[path] = RRect.fromRectAndRadius(
      box,
      Radius.circular(box.shortestSide / 2),
    );
  }
  return path;
}

/// The outline that [draw] gives in [box], for one that is no border, such as a slice or a ring. [kind], a word and
/// the measures [draw] uses, tells it from others of the same size.
Path neumorphicShape(Object kind, Rect box, Path Function(Rect box) draw) =>
    _Free(kind, draw).neumorphicPath(box);

class _Free extends ShapeBorder {
  const _Free(this.kind, this.draw);

  final Object kind;
  final Path Function(Rect box) draw;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => draw(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => draw(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) => other is _Free && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;
}

/// The outline of a border, for shadows that need no blur.
extension NeumorphicOutline on ShapeBorder {
  /// As [getOuterPath], for [neumorphicPaintInside] and [neumorphicPaintSoft].
  Path neumorphicPath(Rect rect, {TextDirection? textDirection}) {
    final path = getOuterPath(rect, textDirection: textDirection);
    if (_boxes[path] != null) return path;
    final round = RawCornerBorder.maybeRRect(
      this,
      rect,
      textDirection: textDirection,
    );
    if (round != null) return neumorphicRound(round);
    _shapes[path] = (this, rect, textDirection);
    return path;
  }
}

/// Draws [shadows] round [shape], but not over it. It is fastest for a rounded rectangle.
void neumorphicPaintAround(
  Canvas canvas,
  Path shape,
  List<(Offset by, Color color, double blur)> shadows,
) {
  if (_boxes[shape] case final box?) {
    for (final (by, color, blur) in shadows) {
      paintSoftShadow(
        canvas,
        box,
        color: color,
        sigma: blur,
        offset: by,
        outside: true,
      );
    }
    return;
  }
  var reach = 0.0;
  for (final (by, _, blur) in shadows) {
    reach = math.max(reach, by.distance + 3 * blur + 1);
  }
  canvas.saveLayer(shape.getBounds().inflate(reach), Paint());
  for (final (by, color, blur) in shadows) {
    neumorphicPaintSoft(canvas, shape, by, color, blur: blur);
  }
  canvas
    ..drawPath(
      shape,
      Paint()
        ..isAntiAlias = true
        ..blendMode = BlendMode.dstOut,
    )
    ..restore();
}

/// Draws a shadow in [color] along the inside of [shape], as if the shape were moved by [by]. [canvas] must be clipped
/// to [shape]; [pad] is how far outside the shape the shadow begins.
///
/// A rounded rectangle needs no blur, and with [kept] each size of it is drawn only once.
void neumorphicPaintInside(
  Canvas canvas,
  Path shape,
  Offset by,
  Color color, {
  required double blur,
  required double pad,
  NeumorphicKeptShades? kept,
}) {
  final box = _boxes[shape];
  if (box != null) {
    if (kept != null && _oneCorner(box)) {
      kept.paint(
        canvas,
        box,
        (by, blur),
        color,
        reach: 1,
        // A pixel past the edge, or the picture would run out to nothing on it.
        draw: (canvas) => paintInnerShadow(
          canvas,
          RawCornerBorder.outsetRRect(box, 1),
          color: const Color(0xFFFFFFFF),
          sigma: blur,
          offset: by,
          spread: 1,
        ),
      );
    } else {
      paintInnerShadow(canvas, box, color: color, sigma: blur, offset: by);
    }
    return;
  }
  if (_shapes[shape] case (final border, final rect, final direction)?) {
    paintInnerShadow(
      canvas,
      RRect.fromRectXY(rect, 0, 0),
      color: color,
      sigma: blur,
      offset: by,
      shape: border,
      textDirection: direction,
    );
    return;
  }
  canvas.drawPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(shape.getBounds().inflate(pad))
      ..addPath(shape, by),
    Paint()
      ..isAntiAlias = true
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
  );
}

// Whether [box] has one round corner all four ways, by which its picture is known.
bool _oneCorner(RRect box) {
  final r = box.tlRadius;
  return r.x == r.y &&
      r == box.trRadius &&
      r == box.brRadius &&
      r == box.blRadius;
}

/// Draws the shadow of [shape] in [color], moved by [by] and softened by [blur]. A rounded rectangle needs no blur, and
/// with [kept] each size of it is drawn only once.
void neumorphicPaintSoft(
  Canvas canvas,
  Path shape,
  Offset by,
  Color color, {
  required double blur,
  NeumorphicKeptShades? kept,
}) {
  final box = _boxes[shape];
  if (box == null) {
    if (_shapes[shape] case (final border, final rect, final direction)?) {
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(rect, 0, 0),
        color: color,
        sigma: blur,
        offset: by,
        shape: border,
        textDirection: direction,
      );
      return;
    }
    canvas.drawPath(
      shape.shift(by),
      Paint()
        ..isAntiAlias = true
        ..color = color
        ..maskFilter = blur > 0
            ? MaskFilter.blur(BlurStyle.normal, blur)
            : null,
    );
    return;
  }
  if (kept == null || !_oneCorner(box)) {
    paintSoftShadow(canvas, box, color: color, sigma: blur, offset: by);
    return;
  }
  final moved = box.shift(by);
  kept.paint(
    canvas,
    moved,
    (null, blur),
    color,
    reach: 3 * blur + 1,
    draw: (canvas) => paintSoftShadow(
      canvas,
      moved,
      color: const Color(0xFFFFFFFF),
      sigma: blur,
    ),
  );
}
