/// Soft shadows of rounded boxes that cost no blur: [paintSoftShadow] round a
/// box, [paintInnerShadow] inside one, [paintSoftBorder] along its edge, and
/// [RawBoxDecoration], a [BoxDecoration] that draws its own so.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show VertexMode, Vertices;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Paints the shadow [box] casts, moved by [offset] and larger by [spread] on
/// each side, as [Canvas.drawRRect] does with a [MaskFilter.blur] of [sigma].
///
/// It costs a frame no pass of its own. On the web the engine blurs the shadow
/// of a pill, a key or any small box in several passes, and does so again in
/// every frame the shadow is in, also while the page only scrolls. Here the
/// shadow is worked out at the corners of a fine net as it is painted, and the
/// net is drawn like any other shape.
///
/// It lies under the whole box, as a shadow drawn with a blur does. With
/// [outside] nothing is drawn within [box], for a box that lets show what is
/// behind it, a pane of glass say: no layer is needed to take the shadow out from
/// under it. Its inner edge is then one pixel of the screen wide, as the box's own
/// is: [pixelRatio] is how many of them a logical pixel has
/// (`MediaQuery.devicePixelRatioOf`), 3 where it isn't said, as on most phones.
///
/// ```dart
/// paintSoftShadow(
///   canvas,
///   RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
///   color: const Color(0x33000000),
///   sigma: 3,
///   offset: const Offset(0, 2),
/// );
/// ```
///
/// {@category Shapes & painting}
void paintSoftShadow(
  Canvas canvas,
  RRect box, {
  required Color color,
  required double sigma,
  Offset offset = Offset.zero,
  double spread = 0,
  bool outside = false,
  double pixelRatio = 3,
}) {
  // Two corners rounder than the box is high share its side, as in
  // [Canvas.drawRRect].
  box = box.scaleRadii();
  final cast = (spread == 0 ? box : box.inflate(spread)).scaleRadii().shift(
    offset,
  );
  if (color.a <= 0 || cast.isEmpty) return;
  if (outside && !box.isEmpty) {
    if (sigma <= 0) {
      if (offset.distance <= spread) {
        canvas.drawDRRect(cast, box, Paint()..color = color);
      } else {
        canvas
          ..save()
          ..clipPath(
            Path()
              ..fillType = PathFillType.evenOdd
              ..addRect(
                cast.outerRect.expandToInclude(box.outerRect).inflate(1),
              )
              ..addRRect(box),
          )
          ..drawRRect(cast, Paint()..color = color)
          ..restore();
      }
      return;
    }
    _paintRings(canvas, box, _SoftBox(cast, sigma), color, 0.5 / pixelRatio);
    return;
  }
  if (sigma <= 0) {
    canvas.drawRRect(cast, Paint()..color = color);
    return;
  }
  _paintNet(
    canvas,
    _SoftBox(cast, sigma),
    cast.outerRect.inflate(3 * sigma),
    color,
    inside: false,
  );
}

/// Paints the shade that falls into [box] from its edges: [color] everywhere
/// but on [box] moved by [offset] and smaller by [spread] on each side, its
/// edge as soft as a [MaskFilter.blur] of [sigma] makes it.
///
/// Clip [canvas] to [box] first: the shade fills the box's corners, too.
///
/// It costs a frame no pass of its own. Taken out of a layer, or drawn as one
/// blurred outline with a hole, a shade like this costs several, again in every
/// frame it is in.
///
/// ```dart
/// final well = RRect.fromRectAndRadius(
///   Offset.zero & size,
///   const Radius.circular(8),
/// );
/// canvas
///   ..save()
///   ..clipRRect(well);
/// paintInnerShadow(
///   canvas,
///   well,
///   color: const Color(0x66000000),
///   sigma: 2,
///   offset: const Offset(0, 1),
/// );
/// canvas.restore();
/// ```
///
/// {@category Shapes & painting}
void paintInnerShadow(
  Canvas canvas,
  RRect box, {
  required Color color,
  required double sigma,
  Offset offset = Offset.zero,
  double spread = 0,
}) {
  if (color.a <= 0 || box.isEmpty) return;
  box = box.scaleRadii();
  final lit = (spread == 0 ? box : box.deflate(spread)).shift(offset);
  if (lit.width <= 0 || lit.height <= 0) {
    canvas.drawRect(box.outerRect, Paint()..color = color);
    return;
  }
  if (sigma <= 0) {
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.outerRect)
        ..addRRect(lit),
      Paint()..color = color,
    );
    return;
  }
  _paintNet(canvas, _SoftBox(lit, sigma), box.outerRect, color, inside: true);
}

/// Paints a line [width] wide along the edge of [box], half of it on either side,
/// as [Canvas.drawRRect] does with a [PaintingStyle.stroke] and a
/// [MaskFilter.blur] of [sigma]: a glow along a rim, or, on a canvas clipped to
/// [box], a rim that rolls away.
///
/// It costs a frame no pass of its own, as [paintSoftShadow] doesn't.
///
/// ```dart
/// paintSoftBorder(
///   canvas,
///   RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
///   color: const Color(0x6637B6FF),
///   width: 2,
///   sigma: 3,
/// );
/// ```
///
/// {@category Shapes & painting}
void paintSoftBorder(
  Canvas canvas,
  RRect box, {
  required Color color,
  required double width,
  required double sigma,
}) {
  if (color.a <= 0 || width <= 0 || box.isEmpty) return;
  if (sigma <= 0) {
    canvas.drawRRect(
      box,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
    return;
  }
  box = box.scaleRadii();
  final outer = box.inflate(width / 2), inner = box.deflate(width / 2);
  _paintNet(
    canvas,
    _SoftBox(outer, sigma),
    outer.outerRect.inflate(3 * sigma),
    color,
    inside: false,
    without: inner.width <= 0 || inner.height <= 0
        ? null
        : _SoftBox(inner, sigma),
    more: width,
  );
}

/// A [BoxDecoration] whose [boxShadow] is drawn by [paintSoftShadow]: the same
/// look, and no blur in every frame it is in.
///
/// Worth it round what is small or fully round, a pill, a chip, a strip of light,
/// and round what a page has many of. One card's shadow costs little either way.
///
/// ```dart
/// const DecoratedBox(
///   decoration: RawBoxDecoration(
///     color: Color(0xFFFFB454),
///     borderRadius: BorderRadius.all(Radius.circular(2)),
///     boxShadow: [BoxShadow(color: Color(0x8CFFB454), blurRadius: 6)],
///   ),
///   child: SizedBox(width: 4, height: 120),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawBoxDecoration extends BoxDecoration {
  /// A box decoration with these parts, each as in [BoxDecoration].
  const RawBoxDecoration({
    super.color,
    super.image,
    super.border,
    super.borderRadius,
    super.boxShadow,
    super.gradient,
    super.backgroundBlendMode,
    super.shape,
  });

  static RawBoxDecoration _of(BoxDecoration box) => RawBoxDecoration(
    color: box.color,
    image: box.image,
    border: box.border,
    borderRadius: box.borderRadius,
    boxShadow: box.boxShadow,
    gradient: box.gradient,
    backgroundBlendMode: box.backgroundBlendMode,
    shape: box.shape,
  );

  @override
  RawBoxDecoration copyWith({
    Color? color,
    DecorationImage? image,
    BoxBorder? border,
    BorderRadiusGeometry? borderRadius,
    List<BoxShadow>? boxShadow,
    Gradient? gradient,
    BlendMode? backgroundBlendMode,
    BoxShape? shape,
  }) => _of(
    super.copyWith(
      color: color,
      image: image,
      border: border,
      borderRadius: borderRadius,
      boxShadow: boxShadow,
      gradient: gradient,
      backgroundBlendMode: backgroundBlendMode,
      shape: shape,
    ),
  );

  @override
  RawBoxDecoration scale(double factor) => _of(super.scale(factor));

  @override
  RawBoxDecoration? lerpFrom(Decoration? a, double t) =>
      switch (super.lerpFrom(a, t)) {
        final box? => _of(box),
        null => null,
      };

  @override
  RawBoxDecoration? lerpTo(Decoration? b, double t) =>
      switch (super.lerpTo(b, t)) {
        final box? => _of(box),
        null => null,
      };

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _BoxPainter(this, onChanged);
}

class _BoxPainter extends BoxPainter {
  _BoxPainter(this.decoration, super.onChanged)
    : _box = BoxDecoration(
        color: decoration.color,
        image: decoration.image,
        border: decoration.border,
        borderRadius: decoration.borderRadius,
        gradient: decoration.gradient,
        backgroundBlendMode: decoration.backgroundBlendMode,
        shape: decoration.shape,
      ).createBoxPainter(onChanged);

  final RawBoxDecoration decoration;
  final BoxPainter _box;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    for (final shadow in decoration.boxShadow ?? const <BoxShadow>[]) {
      final bounds = rect.inflate(shadow.spreadRadius);
      final box = decoration.shape == BoxShape.circle
          ? RRect.fromRectAndRadius(
              Rect.fromCircle(
                center: bounds.center,
                radius: bounds.shortestSide / 2,
              ),
              Radius.circular(bounds.shortestSide / 2),
            )
          : (decoration.borderRadius ?? BorderRadius.zero)
                .resolve(configuration.textDirection)
                .toRRect(bounds)
                .scaleRadii();
      final paint = shadow.toPaint();
      // Without a mask it has no softness, or a test turned shadows off.
      if (shadow.blurStyle == BlurStyle.normal && paint.maskFilter != null) {
        paintSoftShadow(
          canvas,
          box,
          color: shadow.color,
          sigma: shadow.blurSigma,
          offset: shadow.offset,
        );
      } else {
        canvas.drawRRect(box.shift(shadow.offset), paint);
      }
    }
    _box.paint(canvas, offset, configuration);
  }

  @override
  void dispose() {
    _box.dispose();
    super.dispose();
  }
}

void _paintNet(
  Canvas canvas,
  _SoftBox soft,
  Rect area,
  Color color, {
  required bool inside,
  _SoftBox? without,
  double more = 0,
}) {
  final box = soft.box;
  final step = _step(soft.sigma, color.a);
  final xs = _knots(
    area.left,
    area.right,
    box.left,
    box.right,
    math.max(box.tlRadiusX, box.blRadiusX),
    math.max(box.trRadiusX, box.brRadiusX),
    3 * soft.sigma,
    more,
    step,
  );
  final ys = _knots(
    area.top,
    area.bottom,
    box.top,
    box.bottom,
    math.max(box.tlRadiusY, box.trRadiusY),
    math.max(box.blRadiusY, box.brRadiusY),
    3 * soft.sigma,
    more,
    step,
  );
  final columns = xs.length, rows = ys.length;
  final cover = soft.at(xs, ys);
  if (without != null) {
    final less = without.at(xs, ys);
    for (var i = 0; i < cover.length; i++) {
      cover[i] = math.max(0, cover[i] - less[i]);
    }
  }
  final shade = Uint8List(columns * rows);
  for (var i = 0; i < shade.length; i++) {
    final share = inside ? 1 - cover[i] : cover[i];
    shade[i] = (color.a * share * 255).round();
  }
  final net = <int>[];
  final places = <double>[];
  final colors = <int>[];
  final rgb = color.withValues(alpha: 0).toARGB32() & 0xFFFFFF;
  // The points the net needs, each once.
  final known = Int32List(columns * rows)..fillRange(0, columns * rows, -1);
  int point(int row, int column) {
    final i = row * columns + column;
    if (known[i] >= 0) return known[i];
    places
      ..add(xs[column])
      ..add(ys[row]);
    colors.add((shade[i] << 24) | rgb);
    return known[i] = colors.length - 1;
  }

  final middle = box.center;
  for (var row = 0; row < rows - 1; row++) {
    final low = ys[row] + ys[row + 1] > 2 * middle.dy;
    // Whether the shade is one and the same all over a cell.
    bool even(int column) {
      final i = row * columns + column, one = shade[i];
      return shade[i + 1] == one &&
          shade[i + columns] == one &&
          shade[i + columns + 1] == one;
    }

    for (var column = 0; column < columns - 1; column++) {
      var next = column + 1;
      if (even(column)) {
        // Such cells are drawn as one, and not at all where there is no shade.
        while (next < columns - 1 && even(next)) {
          next++;
        }
        if (shade[row * columns + column] == 0) {
          column = next - 1;
          continue;
        }
      }
      final a = point(row, column), b = point(row, next);
      final c = point(row + 1, column), d = point(row + 1, next);
      // Each cell is halved along the corner it lies in, not across it.
      if ((xs[column] + xs[next] > 2 * middle.dx) == low) {
        net.addAll([a, b, c, b, d, c]);
      } else {
        net.addAll([a, b, d, a, d, c]);
      }
      column = next - 1;
    }
  }
  if (net.isEmpty) return;
  final points = Vertices.raw(
    VertexMode.triangles,
    Float32List.fromList(places),
    colors: Int32List.fromList(colors),
    indices: Uint16List.fromList(net),
  );
  canvas.drawVertices(points, BlendMode.dst, Paint());
  points.dispose();
}

// The shadow round [box] alone: rings of points, each further out than the last.
// The first two are [half] on either side of the box's edge, which so is as smooth
// as the box's own.
void _paintRings(
  Canvas canvas,
  RRect box,
  _SoftBox soft,
  Color color,
  double half,
) {
  final cast = soft.box, reach = 3 * soft.sigma;
  final far =
      reach +
      [
        box.left - cast.left,
        box.top - cast.top,
        cast.right - box.right,
        cast.bottom - box.bottom,
      ].reduce(math.max);
  if (far <= 0) return;
  final step = math.max(_step(soft.sigma, color.a), 0.5);
  final count = math.min(_most, (far / step).ceil());
  final rings = [
    -half,
    half,
    for (var i = 1; i <= count; i++)
      if (far * i / count > half) far * i / count,
  ];
  final edge = _edge(box, soft, step);
  final places = Float32List(edge.length * rings.length * 2);
  final colors = Int32List(edge.length * rings.length);
  final rgb = color.withValues(alpha: 0).toARGB32() & 0xFFFFFF;
  final net = <int>[];
  var i = 0;
  for (final (ring, out) in rings.indexed) {
    for (final (column, (at, away)) in edge.indexed) {
      final point = at + away * out;
      places[2 * i] = point.dx;
      places[2 * i + 1] = point.dy;
      final share = ring == 0 ? 0.0 : soft.atPoint(point);
      colors[i] = ((color.a * share * 255).round() << 24) | rgb;
      if (ring > 0) {
        final a = i - edge.length;
        final next = column + 1 == edge.length ? 1 - edge.length : 1;
        final b = a + next, c = i, d = i + next;
        net.addAll([a, b, c, b, d, c]);
      }
      i++;
    }
  }
  final points = Vertices.raw(
    VertexMode.triangles,
    places,
    colors: colors,
    indices: Uint16List.fromList(net),
  );
  canvas.drawVertices(points, BlendMode.dst, Paint());
  points.dispose();
}

// Points along the edge of [box], clockwise from the end of its top left corner,
// each with the way out from there: close together in a corner and beside it, where
// the shadow of [soft] falls off along the edge, too.
List<(Offset, Offset)> _edge(RRect box, _SoftBox soft, double step) {
  final all = <(Offset, Offset)>[];
  void side(Offset from, Offset to, Offset away) {
    final length = (to - from).distance;
    if (length <= 0) return;
    final close = 4 * soft.sigma + (soft.box.center - box.center).distance;
    final at = <double>[
      for (var d = step; d < close && d < length / 2; d += step) d,
    ];
    for (final d in [...at, for (final d in at.reversed) length - d]) {
      all.add((Offset.lerp(from, to, d / length)!, away));
    }
  }

  void corner(Offset middle, Radius radius, double start) {
    final r = math.max(radius.x, radius.y);
    // A corner is round to a twentieth of a pixel, and as far out as the shadow
    // reaches its points are no further apart than elsewhere.
    final count = math.max(
      r <= 0 ? 0 : (math.pi / 4 / math.sqrt(0.1 / math.max(r, 0.1))).ceil(),
      (math.pi / 2 * (r + 1.5 * soft.sigma) / (2 * step)).ceil(),
    );
    for (var i = 0; i <= count; i++) {
      final angle = start + math.pi / 2 * i / count;
      final x = math.cos(angle), y = math.sin(angle);
      // Straight out from an oval is not away from its middle.
      final away = Offset(x * radius.y, y * radius.x);
      all.add((
        middle + Offset(x * radius.x, y * radius.y),
        away.distance == 0 ? Offset(x, y) : away / away.distance,
      ));
    }
  }

  final r = box.scaleRadii();
  final (tl, tr, br, bl) = (r.tlRadius, r.trRadius, r.brRadius, r.blRadius);
  side(
    r.outerRect.topLeft + Offset(tl.x, 0),
    r.outerRect.topRight - Offset(tr.x, 0),
    const Offset(0, -1),
  );
  corner(r.outerRect.topRight + Offset(-tr.x, tr.y), tr, -math.pi / 2);
  side(
    r.outerRect.topRight + Offset(0, tr.y),
    r.outerRect.bottomRight - Offset(0, br.y),
    const Offset(1, 0),
  );
  corner(r.outerRect.bottomRight - Offset(br.x, br.y), br, 0);
  side(
    r.outerRect.bottomRight - Offset(br.x, 0),
    r.outerRect.bottomLeft + Offset(bl.x, 0),
    const Offset(0, 1),
  );
  corner(r.outerRect.bottomLeft + Offset(bl.x, -bl.y), bl, math.pi / 2);
  side(
    r.outerRect.bottomLeft - Offset(0, bl.y),
    r.outerRect.topLeft + Offset(0, tl.y),
    const Offset(-1, 0),
  );
  corner(r.outerRect.topLeft + Offset(tl.x, tl.y), tl, math.pi);
  return all;
}

// How far apart the net's lines are where the shade changes. Between them it runs
// straight, so the closer they are the truer it is. In a narrow faint shadow no
// eye finds the corners of a line, in a wide one it does.
double _step(double sigma, double strength) =>
    sigma * (sigma < 2 ? (0.45 / math.sqrt(strength)).clamp(0.45, 1.0) : 0.45);

// The most lines across one soft edge and its corner.
const int _most = 64;

// Where the lines of the net lie from [start] to [end], for a box from [near] to
// [far] with corners of [first] and [last] and an edge soft as far as [reach]:
// close together round the edges and the corners, and [more] on from there, none
// where the shade runs straight.
Float32List _knots(
  double start,
  double end,
  double near,
  double far,
  double first,
  double last,
  double reach,
  double more,
  double step,
) {
  final all = <double>[start];
  void close(double from, double to, [int most = _most]) {
    from = math.max(from, all.last);
    to = math.min(to, end);
    if (to <= from) return;
    if (from > all.last) all.add(from);
    final count = math.min(most, ((to - from) / step).ceil());
    for (var i = 1; i <= count; i++) {
      all.add(from + (to - from) * i / count);
    }
  }

  final in1 = near + first + reach + more, in2 = far - last - reach - more;
  if (in1 >= in2) {
    close(near - reach, far + reach, 2 * _most);
  } else {
    close(near - reach, in1);
    close(in2, far + reach);
  }
  if (all.last < end) all.add(end);
  return Float32List.fromList(all);
}

// A box with a soft edge: how much of it lies at a point. Row by row a box is a
// run from its left end to its right, and a run's soft edge is the normal
// curve's: so each row's share is known, and the rows are summed up.
class _SoftBox {
  _SoftBox(this.box, this.sigma) {
    final top = math.max(box.tlRadiusY, box.trRadiusY);
    final foot = math.max(box.blRadiusY, box.brRadiusY);
    _strips(box.top, top, 1);
    if (box.height - top - foot > 0) {
      _add(box.top + top, box.bottom - foot, box.left, box.right);
    }
    _strips(box.bottom, foot, -1);
  }

  final RRect box;
  final double sigma;

  // From where to where each strip reaches: top, foot, left, right.
  final List<double> _runs = [];

  void _add(double top, double foot, double left, double right) =>
      _runs.addAll([top, foot, left, right]);

  // The rows that hold corners, [height] together from the side at [edge] in:
  // [way] is 1 from the top down and -1 from the foot up. They are thin at that
  // side, where a corner takes the most off them.
  void _strips(double edge, double height, int way) {
    if (height <= 0) return;
    final count = (height / (0.4 * sigma)).ceil().clamp(6, 48);
    double at(int i) =>
        edge + way * height * (1 - math.cos(math.pi / 2 * i / count));
    for (var i = 0; i < count; i++) {
      final from = way > 0 ? at(i) : at(i + 1);
      final to = way > 0 ? at(i + 1) : at(i);
      final y = (from + to) / 2;
      double inset(Radius corner, double into) {
        if (corner.x <= 0 || corner.y <= 0 || into >= corner.y) return 0;
        final up = 1 - into / corner.y;
        return corner.x * (1 - math.sqrt(math.max(0, 1 - up * up)));
      }

      _add(
        from,
        to,
        box.left +
            math.max(
              inset(box.tlRadius, y - box.top),
              inset(box.blRadius, box.bottom - y),
            ),
        box.right -
            math.max(
              inset(box.trRadius, y - box.top),
              inset(box.brRadius, box.bottom - y),
            ),
      );
    }
  }

  // The share at [point].
  double atPoint(Offset point) {
    var sum = 0.0;
    for (var run = 0; run < _runs.length; run += 4) {
      final down =
          _under((_runs[run + 1] - point.dy) / sigma) -
          _under((_runs[run] - point.dy) / sigma);
      if (down < 1e-5) continue;
      sum +=
          down *
          (_under((_runs[run + 3] - point.dx) / sigma) -
              _under((_runs[run + 2] - point.dx) / sigma));
    }
    return sum.clamp(0.0, 1.0);
  }

  // The share at each point where [xs] and [ys] cross, row by row.
  Float32List at(Float32List xs, Float32List ys) {
    final all = Float32List(xs.length * ys.length);
    final across = Float32List(xs.length);
    for (var run = 0; run < _runs.length; run += 4) {
      for (var i = 0; i < xs.length; i++) {
        across[i] =
            _under((_runs[run + 3] - xs[i]) / sigma) -
            _under((_runs[run + 2] - xs[i]) / sigma);
      }
      for (var row = 0, at = 0; row < ys.length; row++) {
        final down =
            _under((_runs[run + 1] - ys[row]) / sigma) -
            _under((_runs[run] - ys[row]) / sigma);
        if (down < 1e-5) {
          at += xs.length;
          continue;
        }
        for (var i = 0; i < xs.length; i++, at++) {
          all[at] += down * across[i];
        }
      }
    }
    for (var i = 0; i < all.length; i++) {
      all[i] = all[i].clamp(0.0, 1.0);
    }
    return all;
  }
}

// The share of a normal curve below [z] (Abramowitz and Stegun, 26.2.17).
double _under(double z) {
  final a = z.abs();
  if (a > 4) return z > 0 ? 1 : 0;
  final t = 1 / (1 + 0.2316419 * a);
  final tail =
      0.3989422804 *
      math.exp(-0.5 * a * a) *
      t *
      (0.31938153 +
          t *
              (-0.356563782 +
                  t * (1.781477937 + t * (-1.821255978 + t * 1.330274429))));
  return z > 0 ? 1 - tail : tail;
}
