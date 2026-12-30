import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'outline.dart';

// What is soft: shadows, the way a page goes out, its colour. All of it is drawn
// from points with a colour each. A gradient or a blur makes the graphics card
// wait for a program of its own the first time, and on the web that is what a
// first picture waits for; these share one. Not exported.

void _draw(Canvas canvas, ui.Vertices points) =>
    canvas.drawVertices(points, BlendMode.dst, Paint());

/// Fills [box] with [rows] from its top to its foot: at which share of its height
/// each colour lies.
void onePaintRows(Canvas canvas, Rect box, List<(double, Color)> rows) =>
    _drawKept(canvas, box, Object.hashAll(rows), (size) {
      return _grid(Offset.zero & size, 2, [for (final (at, _) in rows) at], (
        _,
        row,
      ) {
        return rows[row].$2;
      });
    });

/// Fills [box] with [colorAt], which is asked at the corners of a fine net.
void onePaintNet(
  Canvas canvas,
  Rect box, {
  required int columns,
  required int rows,
  required Color Function(Offset at) colorAt,
}) {
  final down = [for (var i = 0; i < rows; i++) i / (rows - 1)];
  final points = _grid(
    box,
    columns,
    down,
    (column, row) => colorAt(
      Offset(
        box.left + box.width * column / (columns - 1),
        box.top + box.height * down[row],
      ),
    ),
  );
  _draw(canvas, points);
  points.dispose();
}

ui.Vertices _grid(
  Rect box,
  int columns,
  List<double> down,
  Color Function(int column, int row) colorAt,
) {
  final rows = down.length;
  final places = Float32List(columns * rows * 2);
  final colors = Int32List(columns * rows);
  for (var row = 0, i = 0; row < rows; row++) {
    for (var column = 0; column < columns; column++, i++) {
      places[2 * i] = box.left + box.width * column / (columns - 1);
      places[2 * i + 1] = box.top + box.height * down[row];
      colors[i] = colorAt(column, row).toARGB32();
    }
  }
  return ui.Vertices.raw(
    VertexMode.triangles,
    places,
    colors: colors,
    indices: _net(columns, rows),
  );
}

// The triangles of a net of points; a [ring] is closed from its last column to its
// first.
Uint16List _net(int columns, int rows, {bool ring = false}) {
  final across = ring ? columns : columns - 1;
  final all = Uint16List(across * (rows - 1) * 6);
  var i = 0;
  for (var row = 0; row < rows - 1; row++) {
    for (var column = 0; column < across; column++) {
      final a = row * columns + column;
      final b = row * columns + (column + 1) % columns;
      all
        ..[i++] = a
        ..[i++] = b
        ..[i++] = a + columns
        ..[i++] = b
        ..[i++] = b + columns
        ..[i++] = a + columns;
    }
  }
  return all;
}

/// One shadow: how dark, how far down, how soft.
typedef OneShade = ({double dark, double down, double soft});

/// Draws [shades] round [outline] and nothing within it: some pieces let the page
/// through.
void onePaintShades(Canvas canvas, OneOutline outline, List<OneShade> shades) {
  final box = outline.rect;
  if (box.isEmpty) return;
  _drawKept(
    canvas,
    box,
    Object.hash(
      outline.radius,
      outline.smooth,
      outline.corners,
      Object.hashAll(shades),
    ),
    (_) => _round(outline, shades),
  );
}

// Draws at [box] the points [make] gives for its size. They are kept for the next
// picture: what only moves has the same ones.
void _drawKept(
  Canvas canvas,
  Rect box,
  int kind,
  ui.Vertices Function(Size size) make,
) {
  // A box that lies elsewhere can differ in the last digits of its size.
  int same(double side) => (side * 1024).round();
  final key = Object.hash(same(box.width), same(box.height), kind);
  final points = _known.remove(key) ?? make(box.size);
  if (_known.length > 120) _known.remove(_known.keys.first)?.dispose();
  _known[key] = points;
  canvas
    ..save()
    ..translate(box.left, box.top);
  _draw(canvas, points);
  canvas.restore();
}

final LinkedHashMap<int, ui.Vertices> _known = LinkedHashMap();

// Rings round the outline, each a little further out and as dark as the shadows
// are there.
ui.Vertices _round(OneOutline outline, List<OneShade> shades) {
  final size = outline.rect.size;
  var far = 0.0;
  for (final shade in shades) {
    far = math.max(far, shade.down.abs() + 2.7 * shade.soft);
  }
  final edge = outline.points(2 * far / 2.7);
  final rings = [
    -0.4, 0.35, 0.9, 1.6, //
    for (final share in const [0.14, 0.25, 0.37, 0.5, 0.66, 0.83, 1.0])
      if (far * share > 2.2) far * share,
  ];
  final places = Float32List(edge.length * rings.length * 2);
  final colors = Int32List(edge.length * rings.length);
  var i = 0;
  for (final (ring, out) in rings.indexed) {
    for (final (point, away) in edge) {
      final at = point + away * out;
      places[2 * i] = at.dx;
      places[2 * i + 1] = at.dy;
      var light = 1.0;
      if (ring < rings.length - 1) {
        for (final shade in shades) {
          light *= 1 - shade.dark * _shadeAt(at, size, outline, shade);
        }
      }
      colors[i++] = ((1 - light) * 255).round() << 24;
    }
  }
  return ui.Vertices.raw(
    VertexMode.triangles,
    places,
    colors: colors,
    indices: _net(edge.length, rings.length, ring: true),
  );
}

// How much of a piece of [size], blurred, lies at [at]: row by row, each one from
// its left end to its right.
double _shadeAt(Offset at, Size size, OneOutline outline, OneShade shade) {
  final soft = shade.soft;
  final x = at.dx, y = at.dy - shade.down;
  final top = math.max(0.0, y - 3 * soft);
  final foot = math.min(size.height, y + 3 * soft);
  if (foot <= top) return 0;
  const steps = 12;
  final step = (foot - top) / steps;
  final r = outline.radius;
  final corners = outline.corners;
  var sum = 0.0;
  for (var i = 0; i < steps; i++) {
    final row = top + step * (i + 0.5);
    // How far a round corner takes the row's ends in.
    final into = corners.topLeft && row < r
        ? r - row
        : corners.bottomLeft && row > size.height - r
        ? row - (size.height - r)
        : 0.0;
    final less = into <= 0
        ? 0.0
        : r - math.sqrt(math.max(0, r * r - into * into));
    final z = (row - y) / soft;
    sum +=
        math.exp(-0.5 * z * z) *
        (_under((size.width - less - x) / soft) - _under((less - x) / soft));
  }
  return (sum * step / (soft * 2.5066282746)).clamp(0.0, 1.0);
}

// The share of a normal curve below [z].
double _under(double z) {
  final a = z.abs();
  if (a > 5) return z > 0 ? 1 : 0;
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
