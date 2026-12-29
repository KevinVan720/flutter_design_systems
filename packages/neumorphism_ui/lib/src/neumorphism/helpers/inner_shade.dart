// The light and the shade inside a sunken shape. Each is a colour everywhere outside the shape moved a little, its edge
// soft, on a canvas clipped to the shape.
import 'package:flutter/widgets.dart';

import 'kept_shades.dart';

// The round box an outline was made from: a path does not say what was put into it.
final _boxes = Expando<RRect>('the round box of an outline');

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

/// What [paint] draws round [shape], within [reach] of it, and never over it.
///
/// The shape is taken out of a layer. A canvas clipped to an outline with a hole costs the web's engine a picture of
/// that outline for everything drawn, in every frame.
void neumorphicPaintAround(
  Canvas canvas,
  Path shape,
  double reach,
  VoidCallback paint,
) {
  canvas.saveLayer(shape.getBounds().inflate(reach), Paint());
  paint();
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
/// In a round box ([neumorphicRound]) the colour is laid over the shape and a soft box taken out of it. Blurred as one
/// outline with a hole, the web's engine draws a picture of it for every place a scroll takes it to, and keeps them all.
/// Any other shape, and a box whose corners differ, is still drawn so. [kept], where given, blurs it once for all round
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
  final soft = MaskFilter.blur(BlurStyle.normal, blur);
  final box = _boxes[shape];
  if (box != null && _oneCorner(box)) {
    if (kept != null) {
      kept.paint(
        canvas,
        box,
        (by, blur),
        color,
        reach: 1,
        draw: (canvas) => canvas
          ..drawColor(const Color(0xFFFFFFFF), BlendMode.srcOver)
          ..drawRRect(
            box.shift(by),
            Paint()
              ..blendMode = BlendMode.dstOut
              ..maskFilter = soft,
          ),
      );
      return;
    }
    // The colour is laid down opaque and thinned with the whole layer: thinned
    // first, its soft edge would be rounded twice and step.
    canvas
      ..saveLayer(
        box.outerRect,
        Paint()..color = Color.from(alpha: color.a, red: 0, green: 0, blue: 0),
      )
      ..drawColor(color.withValues(alpha: 1), BlendMode.srcOver)
      ..drawRRect(
        box.shift(by),
        Paint()
          ..blendMode = BlendMode.dstOut
          ..maskFilter = soft,
      )
      ..restore();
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
      ..maskFilter = soft,
  );
}

// Whether [box] has one round corner all four ways: the only kind whose soft
// edge the engine works out without a picture.
bool _oneCorner(RRect box) {
  final r = box.tlRadius;
  return r.x == r.y &&
      r == box.trRadius &&
      r == box.brRadius &&
      r == box.blRadius;
}

/// Draws the shadow [shape] casts, moved [by] and softened by [blur], in [color]. [kept], where given, blurs it once for
/// all round boxes ([neumorphicRound]) of its size.
void neumorphicPaintSoft(
  Canvas canvas,
  Path shape,
  Offset by,
  Color color, {
  required double blur,
  NeumorphicKeptShades? kept,
}) {
  final soft = Paint()
    ..isAntiAlias = true
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
  final box = _boxes[shape];
  if (kept == null || box == null || !_oneCorner(box)) {
    canvas.drawPath(shape.shift(by), soft..color = color);
    return;
  }
  final moved = box.shift(by);
  kept.paint(
    canvas,
    moved,
    (null, blur),
    color,
    reach: 3 * blur + 1,
    draw: (canvas) =>
        canvas.drawRRect(moved, soft..color = const Color(0xFFFFFFFF)),
  );
}
