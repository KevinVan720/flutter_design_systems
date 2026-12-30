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

/// The outline of [box], which [neumorphicPaintInside] still knows as a round box. Nothing is added to it afterwards.
Path neumorphicRound(RRect box) {
  final path = Path()..addRRect(box);
  _boxes[path] = box;
  return path;
}

/// The outline of an oval in [box]. A circle is a round box, too, and [neumorphicPaintInside] knows it as one.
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

/// The outline of a border on a box, whose shades then need no blur: an app's own border's, too.
extension NeumorphicOutline on ShapeBorder {
  /// [getOuterPath], for what is painted with [neumorphicPaintInside] and [neumorphicPaintSoft].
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

/// Draws the shadows [shape] casts round it, never over it: each moved by an offset, in a colour, softened by a blur.
///
/// Round a round box ([neumorphicRound]) that needs no layer ([paintSoftShadow]). Any other shape is taken out of one: a
/// canvas clipped to an outline with a hole costs the web's engine a picture of that outline for everything drawn, in
/// every frame.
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

/// Lays [color] inside [shape] everywhere but over [shape] moved [by], its edge softened by [blur]. [canvas] is clipped
/// to [shape]; [pad] is how far outside it the colour has to start for the soft edge to be full there.
///
/// In a round box ([neumorphicRound]) or a border's outline ([NeumorphicOutline.neumorphicPath]) nothing is blurred
/// ([paintInnerShadow]); any other path is, as an outline with a hole. [kept], where given, draws it once for all round
/// boxes of its size.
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

/// Draws the shadow [shape] casts, moved [by] and softened by [blur], in [color]: that of a round box or a border's outline
/// without a blur ([paintSoftShadow]). [kept], where given, draws it once for all round boxes of its size.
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
