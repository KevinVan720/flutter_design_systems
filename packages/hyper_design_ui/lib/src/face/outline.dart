import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCornerBorder, paintSoftShadow;

// The outline of a piece: straight sides and corners that are quarter circles
// or run into the sides more smoothly. Not exported.

/// An outline round a box, ready to be drawn.
class HyperOutline {
  /// Round [rect] with corners as deep as a circle of [radius]; [smooth] is
  /// how much further along the sides each one reaches (0: a circle).
  factory HyperOutline(
    Rect rect,
    double radius, {
    double smooth = 0,
    HyperRoundedCorners corners = HyperRoundedCorners.all,
  }) {
    final most = rect.shortestSide / 2;
    final r = math.max(0.0, math.min(radius, most));
    // A pill's ends are circles: there is no side left to run into.
    final more = r <= 0 ? 0.0 : math.min(smooth, most / r - 1);
    return HyperOutline._(rect, r, math.max(0, more), corners);
  }

  const HyperOutline._(this.rect, this.radius, this.smooth, this.corners);

  /// The box.
  final Rect rect;

  /// How deep the corners are.
  final double radius;

  /// How much further along the sides they reach.
  final double smooth;

  /// Which corners are round.
  final HyperRoundedCorners corners;

  /// The outline [by] further in; further out when negative, round a nearly
  /// square corner nearly square.
  HyperOutline deflate(double by) => HyperOutline(
    rect.deflate(by),
    by < 0
        ? RawCornerBorder.outsetRadius(radius, -by)
        : math.max(0, radius - by),
    smooth: smooth,
    corners: corners,
  );

  /// It with corners that are quarter circles.
  RRect toRRect() {
    final r = Radius.circular(radius);
    return RRect.fromRectAndCorners(
      rect,
      topLeft: corners.topLeft ? r : Radius.zero,
      topRight: corners.topRight ? r : Radius.zero,
      bottomLeft: corners.bottomLeft ? r : Radius.zero,
      bottomRight: corners.bottomRight ? r : Radius.zero,
    );
  }

  /// Draws it with [paint].
  void draw(Canvas canvas, Paint paint) {
    if (radius <= 0 || corners == HyperRoundedCorners.none) {
      canvas.drawRect(rect, paint);
    } else if (smooth < 0.01) {
      canvas.drawRRect(toRRect(), paint);
    } else {
      canvas
        ..save()
        ..translate(rect.left, rect.top)
        ..drawPath(_path(), paint)
        ..restore();
    }
  }

  /// It as a path in the place of [rect].
  Path toPath() => smooth < 0.01
      ? (Path()..addRRect(toRRect()))
      : _path().shift(rect.topLeft);

  static final LinkedHashMap<Object, Path> _known = LinkedHashMap();

  Path _path() {
    final key = (rect.width, rect.height, radius, smooth, corners);
    final known = _known.remove(key);
    if (known != null) return _known[key] = known;
    if (_known.length > 160) _known.remove(_known.keys.first);
    return _known[key] = _build();
  }

  Path _build() {
    final w = rect.width, h = rect.height;
    final e = radius * (1 + smooth);
    // As deep at its middle as the quarter circle of [radius].
    final k = (8 * (1 - (1 - math.sqrt1_2) / (1 + smooth)) - 4) / 3;
    final c = e * (1 - k);
    final path = Path();
    void corner(bool round, Offset from, Offset a, Offset b, Offset to) {
      if (round) {
        path
          ..lineTo(from.dx, from.dy)
          ..cubicTo(a.dx, a.dy, b.dx, b.dy, to.dx, to.dy);
      } else {
        // The corner itself lies where the two sides meet.
        path.lineTo(
          from.dx == 0 || from.dx == w ? from.dx : to.dx,
          from.dy == 0 || from.dy == h ? from.dy : to.dy,
        );
      }
    }

    path.moveTo(corners.topLeft ? e : 0, 0);
    corner(
      corners.topRight,
      Offset(w - e, 0),
      Offset(w - c, 0),
      Offset(w, c),
      Offset(w, e),
    );
    corner(
      corners.bottomRight,
      Offset(w, h - e),
      Offset(w, h - c),
      Offset(w - c, h),
      Offset(w - e, h),
    );
    corner(
      corners.bottomLeft,
      Offset(e, h),
      Offset(c, h),
      Offset(0, h - c),
      Offset(0, h - e),
    );
    corner(
      corners.topLeft,
      Offset(0, e),
      Offset(0, c),
      Offset(c, 0),
      Offset(e, 0),
    );
    return path..close();
  }
}

/// Which corners of a piece are round.
enum HyperRoundedCorners {
  /// All four.
  all(true, true),

  /// The upper two: a sheet's, the first row's of a group.
  top(true, false),

  /// The lower two: the last row's of a group.
  bottom(false, true),

  /// None.
  none(false, false);

  const HyperRoundedCorners(bool top, bool bottom)
    : topLeft = top,
      topRight = top,
      bottomLeft = bottom,
      bottomRight = bottom;

  /// Whether each one is.
  final bool topLeft, topRight, bottomLeft, bottomRight;
}

/// [outline] as a border, for the shadows that ui_core draws without a blur. Not
/// exported.
@immutable
class HyperOutlineShape extends ShapeBorder {
  /// The outline round any box, as [outline] is round its own.
  const HyperOutlineShape(this.outline);

  /// Its corners are the ones meant.
  final HyperOutline outline;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => HyperOutline(
    rect,
    outline.radius,
    smooth: outline.smooth,
    corners: outline.corners,
  ).toPath();

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is HyperOutlineShape &&
      other.outline.radius == outline.radius &&
      other.outline.smooth == outline.smooth &&
      other.outline.corners == outline.corners;

  @override
  int get hashCode =>
      Object.hash(outline.radius, outline.smooth, outline.corners);
}

/// Paints [shadow], one a style gives [outline], [shown] as far. Not exported.
void hyperPaintOwnShadow(
  Canvas canvas,
  HyperOutline outline,
  BoxShadow shadow,
  double shown,
) {
  final color = shadow.color.withValues(alpha: shadow.color.a * shown);
  final cast = outline.deflate(-shadow.spreadRadius);
  if (shadow.blurStyle == BlurStyle.normal) {
    paintSoftShadow(
      canvas,
      cast.toRRect(),
      color: color,
      sigma: shadow.blurSigma,
      offset: shadow.offset,
      shape: cast.smooth < 0.01 ? null : HyperOutlineShape(cast),
    );
    return;
  }
  canvas
    ..save()
    ..translate(shadow.offset.dx, shadow.offset.dy);
  cast.draw(canvas, shadow.toPaint()..color = color);
  canvas.restore();
}
