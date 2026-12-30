import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCornerBorder, paintSoftShadow;

import 'face.dart';
import 'shadow.dart';

// The outline of a piece: straight sides and corners that are quarter circles
// or run into the sides more smoothly. Not exported.

/// The outline of a box, for drawing it.
class OneOutline {
  /// The outline of [rect] with corners of [radius]. [smooth] is how much longer than a quarter circle they are.
  factory OneOutline(
    Rect rect,
    double radius, {
    double smooth = 0,
    OneRoundedCorners corners = OneRoundedCorners.all,
  }) {
    final most = rect.shortestSide / 2;
    final r = math.max(0.0, math.min(radius, most));
    // A pill's ends are circles: there is no side left to run into.
    final more = r <= 0 || _plain ? 0.0 : math.min(smooth, most / r - 1);
    return OneOutline._(rect, r, math.max(0, more), corners);
  }

  // CanvasKit fills any path but a round box on the processor, in every frame: a
  // page of large cards would scroll at a quarter of the frames in Firefox. It
  // draws a web build without WebAssembly; the others take the corner that runs
  // into its sides.
  static const bool _plain = kIsWeb && !kIsWasm;

  const OneOutline._(this.rect, this.radius, this.smooth, this.corners);

  /// The box.
  final Rect rect;

  /// The radius of the corners.
  final double radius;

  /// How much longer than a quarter circle they are.
  final double smooth;

  /// Which corners are round.
  final OneRoundedCorners corners;

  /// A copy that is smaller by [by] on each side, or larger if that is negative.
  OneOutline deflate(double by) => OneOutline(
    rect.deflate(by),
    RawCornerBorder.outsetRadius(radius, -by),
    smooth: smooth,
    corners: corners,
  );

  /// The same box with corners that are quarter circles.
  RRect get circles {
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
    if (radius <= 0 || corners == OneRoundedCorners.none) {
      canvas.drawRect(rect, paint);
    } else if (smooth < 0.01) {
      canvas.drawRRect(circles, paint);
    } else {
      canvas
        ..save()
        ..translate(rect.left, rect.top)
        ..drawPath(_path(), paint)
        ..restore();
    }
  }

  /// Points on the outline, clockwise from the upper right corner and seen from the corner of [rect], each with the
  /// direction away from the box. A side has one more at the distance [along] from each corner.
  List<(Offset, Offset)> points(double along) {
    final w = rect.width, h = rect.height;
    final reach = radius * (1 + smooth);
    final k = (8 * (1 - (1 - math.sqrt1_2) / (1 + smooth)) - 4) / 3;
    final all = <(Offset, Offset)>[];
    // [out] and [on]: the ways the side before the corner and the one after it
    // look.
    void corner(bool round, Offset at, Offset out, Offset on, double long) {
      final e = round ? reach : 0.0;
      const steps = 8;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps, s = 1 - t;
        // How far the curve still is from the corner along either side.
        final before = e * (s * s * s + 3 * s * s * t * (1 - k));
        final after = e * (t * t * t + 3 * t * t * s * (1 - k));
        // Its way, turned out of the piece.
        final turnA = s * s * k + 2 * s * t * (1 - k);
        final turnB = t * t * k + 2 * s * t * (1 - k);
        final away = e == 0
            ? out * math.cos(t * math.pi / 2) + on * math.sin(t * math.pi / 2)
            : out * turnA + on * turnB;
        all.add((
          at - on * before - out * after,
          away / math.max(away.distance, 1e-6),
        ));
      }
      final room = long - 2 * reach;
      if (room <= 0) return;
      final step = math.min(along, room / 2);
      final from = at - out * e;
      all
        ..add((from - out * step, on))
        ..add((from - out * (room - step), on));
    }

    const up = Offset(0, -1), right = Offset(1, 0);
    corner(corners.topRight, Offset(w, 0), up, right, h);
    corner(corners.bottomRight, Offset(w, h), right, -up, w);
    corner(corners.bottomLeft, Offset(0, h), -up, -right, h);
    corner(corners.topLeft, Offset.zero, -right, up, w);
    return all;
  }

  /// The same as a path.
  Path toPath() =>
      smooth < 0.01 ? (Path()..addRRect(circles)) : _path().shift(rect.topLeft);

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
enum OneRoundedCorners {
  /// All four.
  all(true, true),

  /// The upper two, as of a sheet or the first row of a group.
  top(true, false),

  /// The lower two, as of the last row of a group.
  bottom(false, true),

  /// None.
  none(false, false);

  const OneRoundedCorners(bool top, bool bottom)
    : topLeft = top,
      topRight = top,
      bottomLeft = bottom,
      bottomRight = bottom;

  /// Whether this corner is round.
  final bool topLeft, topRight, bottomLeft, bottomRight;
}

/// Draws one background behind a long group whose rows are built while it scrolls.
@immutable
class OnePieceDecoration extends Decoration {
  /// A background in [color], with corners as [OneOutline] draws them.
  const OnePieceDecoration({
    required this.color,
    required this.radius,
    this.smooth = 0,
    this.shadow = 0,
    this.isDark = false,
    this.rim,
    this.shadows,
  });

  /// Its colour.
  final Color color;

  /// The radius of the corners.
  final double radius;

  /// How much longer than a quarter circle they are.
  final double smooth;

  /// The opacity of its shadow, which a card on a page with a `OneGlow` has; 0 for none.
  final double shadow;

  /// Whether it is for dark mode.
  final bool isDark;

  /// The border of a style.
  final BorderSide? rim;

  /// The shadows of a style, in place of its own.
  final List<BoxShadow>? shadows;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _PiecePainter(this);

  @override
  bool operator ==(Object other) =>
      other is OnePieceDecoration &&
      other.color == color &&
      other.radius == radius &&
      other.smooth == smooth &&
      other.shadow == shadow &&
      other.isDark == isDark &&
      other.rim == rim &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(color, radius, smooth, shadow, isDark, rim);
}

class _PiecePainter extends BoxPainter {
  _PiecePainter(this.piece);

  final OnePieceDecoration piece;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final outline = OneOutline(
      offset & configuration.size!,
      piece.radius,
      smooth: piece.smooth,
    );
    if (piece.shadows case final own?) {
      onePaintStyleShadows(canvas, outline, own, 1, isClear: piece.color.a < 1);
    } else if (piece.shadow > 0) {
      onePaintShadow(
        canvas,
        outline,
        OneLift.slight,
        strength: piece.shadow,
        isDark: piece.isDark,
      );
    }
    outline.draw(canvas, Paint()..color = piece.color);
    if (piece.rim case final rim? when rim.style != BorderStyle.none) {
      outline.deflate(rim.width / 2).draw(canvas, rim.toPaint());
    }
  }
}

/// How far the [shadows] of a style reach.
double oneShadowReach(List<BoxShadow>? shadows) => [
  for (final shadow in shadows ?? const <BoxShadow>[])
    shadow.offset.distance + shadow.spreadRadius + shadow.blurRadius * 2,
].fold(0, math.max);

/// Draws the [shadows] of a style; for a surface that lets something through, [isClear], only around it.
void onePaintStyleShadows(
  Canvas canvas,
  OneOutline outline,
  List<BoxShadow> shadows,
  double shown, {
  required bool isClear,
}) {
  if (isClear) {
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(outline.rect.inflate(oneShadowReach(shadows) + 1))
          ..addPath(outline.toPath(), Offset.zero),
      );
  }
  for (final shadow in shadows) {
    onePaintOwnShadow(canvas, outline, shadow, shown);
  }
  if (isClear) canvas.restore();
}

/// [outline] as a border, for the shadows that ui_core draws without a blur.
@immutable
class OneOutlineShape extends ShapeBorder {
  /// A border with the corners of [outline], for any box.
  const OneOutlineShape(this.outline);

  /// Where the corners come from.
  final OneOutline outline;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => OneOutline(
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
      other is OneOutlineShape &&
      other.outline.radius == outline.radius &&
      other.outline.smooth == outline.smooth &&
      other.outline.corners == outline.corners;

  @override
  int get hashCode =>
      Object.hash(outline.radius, outline.smooth, outline.corners);
}

/// Draws [shadow], which a style gave to [outline], with the opacity [shown].
void onePaintOwnShadow(
  Canvas canvas,
  OneOutline outline,
  BoxShadow shadow,
  double shown,
) {
  final color = shadow.color.withValues(alpha: shadow.color.a * shown);
  final cast = outline.deflate(-shadow.spreadRadius);
  if (shadow.blurStyle == BlurStyle.normal) {
    paintSoftShadow(
      canvas,
      cast.circles,
      color: color,
      sigma: shadow.blurSigma,
      offset: shadow.offset,
      shape: cast.smooth < 0.01 ? null : OneOutlineShape(cast),
    );
    return;
  }
  canvas
    ..save()
    ..translate(shadow.offset.dx, shadow.offset.dy);
  cast.draw(canvas, shadow.toPaint()..color = color);
  canvas.restore();
}
