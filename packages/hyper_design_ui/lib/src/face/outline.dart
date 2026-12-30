import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCornerBorder, paintSoftShadow;

// The outline of a piece: straight sides and corners that are quarter circles
// or run into the sides more smoothly. Not exported.

/// The outline of a box, for drawing it.
class HyperOutline {
  /// The outline of [rect] with corners of [radius]. [smooth] is how much longer than a quarter circle they are.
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

  /// The radius of the corners.
  final double radius;

  /// How much longer than a quarter circle they are.
  final double smooth;

  /// Which corners are round.
  final HyperRoundedCorners corners;

  /// A copy that is smaller by [by] on each side, or larger if that is negative.
  HyperOutline deflate(double by) => HyperOutline(
    rect.deflate(by),
    by < 0
        ? RawCornerBorder.outsetRadius(radius, -by)
        : math.max(0, radius - by),
    smooth: smooth,
    corners: corners,
  );

  /// The same box with corners that are quarter circles.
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

  /// The same as a path.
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

/// Which corners of a surface are round.
enum HyperRoundedCorners {
  /// All four.
  all(true, true),

  /// The upper two, as of a sheet or the first row of a group.
  top(true, false),

  /// The lower two, as of the last row of a group.
  bottom(false, true),

  /// None.
  none(false, false);

  const HyperRoundedCorners(bool top, bool bottom)
    : topLeft = top,
      topRight = top,
      bottomLeft = bottom,
      bottomRight = bottom;

  /// Whether this corner is round.
  final bool topLeft, topRight, bottomLeft, bottomRight;
}

/// [outline] as a border, for the shadows that ui_core draws without a blur.
@immutable
class HyperOutlineShape extends ShapeBorder {
  /// A border with the corners of [outline], for any box.
  const HyperOutlineShape(this.outline);

  /// Where the corners come from.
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

/// Draws [shadow], which a style gave to [outline], with the opacity [shown].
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
