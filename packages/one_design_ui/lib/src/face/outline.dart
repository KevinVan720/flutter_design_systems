import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCornerBorder, paintSoftShadow;

import 'face.dart';
import 'shadow.dart';

// The outline of a piece: straight sides and corners that are quarter circles
// or run into the sides more smoothly. Not exported.

/// An outline round a box, ready to be drawn.
class OneOutline {
  /// Round [rect] with corners as deep as a circle of [radius]; [smooth] is
  /// how much further along the sides each one reaches (0: a circle).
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

  /// How deep the corners are.
  final double radius;

  /// How much further along the sides they reach.
  final double smooth;

  /// Which corners are round.
  final OneRoundedCorners corners;

  /// The outline [by] further in; further out when negative.
  OneOutline deflate(double by) => OneOutline(
    rect.deflate(by),
    RawCornerBorder.outsetRadius(radius, -by),
    smooth: smooth,
    corners: corners,
  );

  /// It with quarter circles for corners.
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

  /// Points along it, from the upper right corner on as the clock goes, seen from
  /// the corner of [rect], each with the way that leads out of the piece there.
  /// Next to each corner a side has one more, [along] it.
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

  /// It as a path in the place of [rect].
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

/// Which corners of a piece are round.
enum OneRoundedCorners {
  /// All four.
  all(true, true),

  /// The upper two: a sheet's, the first row's of a group.
  top(true, false),

  /// The lower two: the last row's of a group.
  bottom(false, true),

  /// None.
  none(false, false);

  const OneRoundedCorners(bool top, bool bottom)
    : topLeft = top,
      topRight = top,
      bottomLeft = bottom,
      bottomRight = bottom;

  /// Whether each one is.
  final bool topLeft, topRight, bottomLeft, bottomRight;
}

/// Draws a piece in one colour under a long group, whose rows are built as they
/// come. Not exported.
@immutable
class OnePieceDecoration extends Decoration {
  /// A piece in [color] with corners as [OneOutline] draws them.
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

  /// How deep the corners are.
  final double radius;

  /// How much further along the sides they reach.
  final double smooth;

  /// How strong its shadow is, that of a card on a page with a soft colour; 0
  /// for none.
  final double shadow;

  /// Whether it is in the dark look.
  final bool isDark;

  /// The line a style puts round it.
  final BorderSide? rim;

  /// The shadows a style gives it, in place of its own.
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

/// How far the [shadows] a style gives reach. Not exported.
double oneShadowReach(List<BoxShadow>? shadows) => [
  for (final shadow in shadows ?? const <BoxShadow>[])
    shadow.offset.distance + shadow.spreadRadius + shadow.blurRadius * 2,
].fold(0, math.max);

/// Paints the [shadows] a style gives a piece; round one that lets its ground
/// through, [isClear], they show round it alone. Not exported.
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

/// [outline] as a border, for the shadows that ui_core draws without a blur. Not
/// exported.
@immutable
class OneOutlineShape extends ShapeBorder {
  /// The outline round any box, as [outline] is round its own.
  const OneOutlineShape(this.outline);

  /// Its corners are the ones meant.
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

/// Paints [shadow], one a style gives [outline], [shown] as far. Not exported.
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
