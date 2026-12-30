/// [RawMarks]: many dots and lines drawn as one.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// Many small marks of one colour, dots and lines, that a canvas draws at once: a
/// screen of dots, hatching, a grain, the line of a pen that swells and thins.
///
/// They look as [Canvas.drawCircle], [Canvas.drawLine] and a filled [Path] draw
/// them, and cost a browser far less. Its renderer takes every dot of
/// [Canvas.drawPoints] and every line by itself, and works out a path of many
/// corners pixel by pixel, all of it again in every frame, also while a page only
/// scrolls: a card inked with a brush keeps a phone busy for longer than a frame
/// has. These are triangles, whose soft edges are as wide as a pixel.
///
/// Add the marks where a painter paints, and draw them there. Marks that lie over
/// each other add up where [paint] is given a colour that shows through, as marks
/// drawn one by one do.
///
/// ```dart
/// final marks = RawMarks();
/// for (var y = 3.0; y < size.height; y += 6) {
///   for (var x = 3.0; x < size.width; x += 6) {
///     marks.addDot(Offset(x, y), 1.2);
///   }
/// }
/// marks
///   ..addLine(Offset.zero, Offset(size.width, size.height), 2)
///   ..paint(canvas, const Color(0xFF222222));
/// ```
///
/// {@category Shapes & painting}
class RawMarks {
  /// No marks yet, for a screen with [pixelRatio] pixels to a logical one: that of
  /// the app's first view when null.
  RawMarks({double? pixelRatio})
    : _soft =
          0.5 /
          (pixelRatio ??
              PlatformDispatcher.instance.views.firstOrNull?.devicePixelRatio ??
              3);

  // How far a soft edge reaches to either side of where a mark ends: half a pixel.
  final double _soft;

  final List<_Net> _nets = [];

  // One that has room for [points] more.
  _Net _room(int points) {
    if (_nets.isEmpty || _nets.last.length + points > 0xFFFF) {
      _nets.add(_Net());
    }
    return _nets.last;
  }

  /// Adds a dot of [radius] round [center].
  void addDot(Offset center, double radius) {
    if (radius <= 0) return;
    // As many corners as leave it round to an eighth of a pixel.
    final corners = (math.pi / math.sqrt(0.5 * _soft / math.max(radius, _soft)))
        .ceil()
        .clamp(6, 48);
    final net = _room(2 * corners);
    final first = net.length;
    final step = 2 * math.pi / corners;
    // Its corners stand out so far that it is as large as the round dot.
    radius *= math.sqrt(step / math.sin(step));
    final within = (radius - _soft).abs(), beyond = radius + _soft;
    // One smaller than a pixel or two is paler, so that it holds as much ink.
    final share = radius < 3 * _soft
        ? 3 *
              radius *
              radius /
              (within * within + within * beyond + beyond * beyond)
        : 1.0;
    for (var i = 0; i < corners; i++) {
      final angle = step * i;
      final out = Offset(math.cos(angle), math.sin(angle));
      net
        ..point(center + out * within, share)
        ..point(center + out * beyond, 0);
    }
    for (var i = 0; i < corners; i++) {
      final a = first + 2 * i, b = first + 2 * ((i + 1) % corners);
      if (i > 0 && i < corners - 1) net.cell(first, a, b);
      net
        ..cell(a, a + 1, b)
        ..cell(b, a + 1, b + 1);
    }
  }

  /// Adds a straight line from [from] to [to], [width] wide, with flat ends.
  void addLine(Offset from, Offset to, double width) {
    final half = (to - from).distance / 2;
    if (width <= 0 || half <= 0) return;
    final middle = (from + to) / 2;
    final along = (to - middle) / half;
    final across = Offset(-along.dy, along.dx);
    final net = _room(8);
    final first = net.length;
    final share = _shareOf(width / 2) * _shareOf(half);
    for (final (by, share) in [(-_soft, share), (_soft, 0.0)]) {
      final x = along * (half + by).abs(), y = across * (width / 2 + by).abs();
      net
        ..point(middle - x - y, share)
        ..point(middle + x - y, share)
        ..point(middle + x + y, share)
        ..point(middle - x + y, share);
    }
    net
      ..cell(first, first + 1, first + 2)
      ..cell(first, first + 2, first + 3);
    for (var i = 0; i < 4; i++) {
      final a = first + i, b = first + (i + 1) % 4;
      net
        ..cell(a, a + 4, b)
        ..cell(b, a + 4, b + 4);
    }
  }

  /// Adds a line through [points], half as wide at each as [halves] says, to either
  /// side along [across]: a step of length 1 across the line there. A [closed] one
  /// goes on from its last point to its first.
  void addRibbon(
    List<Offset> points,
    List<Offset> across,
    List<double> halves, {
    bool closed = false,
  }) {
    assert(points.length == across.length && points.length == halves.length);
    final count = points.length;
    if (count < 2) return;
    // A long one is cut where the nets are full.
    const most = 0x3FFF;
    for (var start = 0; start < count - 1; start += most - 1) {
      final end = math.min(start + most, count);
      _ribbon(points, across, halves, [
        for (var i = start; i < end; i++) i,
        if (closed && end == count) 0,
      ]);
    }
  }

  void _ribbon(
    List<Offset> points,
    List<Offset> across,
    List<double> halves,
    List<int> at,
  ) {
    final net = _room(4 * at.length);
    final first = net.length;
    for (final i in at) {
      final half = halves[i], side = across[i];
      final within = side * (half - _soft).abs();
      final beyond = side * (half + _soft);
      final share = _shareOf(half);
      net
        ..point(points[i] - beyond, 0)
        ..point(points[i] - within, share)
        ..point(points[i] + within, share)
        ..point(points[i] + beyond, 0);
    }
    for (var i = 1; i < at.length; i++) {
      for (var k = 0; k < 3; k++) {
        final b = first + 4 * i + k, a = b - 4;
        net
          ..cell(a, a + 1, b)
          ..cell(b, a + 1, b + 1);
      }
    }
  }

  // How much of a pixel in the middle of a mark [half] as wide to either side it
  // covers.
  double _shareOf(double half) => math.min(half / _soft, 1);

  /// Draws them in [color].
  void paint(Canvas canvas, Color color) {
    if (color.a == 0) return;
    // Skia takes a colour from the points, and Impeller the paint's.
    final rgb = color.toARGB32() & 0xFFFFFF;
    final paint = Paint()..color = color;
    for (final net in _nets) {
      final points = Vertices.raw(
        VertexMode.triangles,
        Float32List.fromList(net.places),
        colors: Int32List.fromList([
          for (final share in net.shares) (share << 24) | rgb,
        ]),
        indices: Uint16List.fromList(net.cells),
      );
      canvas.drawVertices(points, BlendMode.srcIn, paint);
      points.dispose();
    }
  }
}

// Points, each with how much of the colour shows there, and the triangles between
// them.
class _Net {
  final List<double> places = [];
  final List<int> shares = [];
  final List<int> cells = [];

  int get length => shares.length;

  void point(Offset at, double share) {
    places
      ..add(at.dx)
      ..add(at.dy);
    shares.add((share * 255).round());
  }

  void cell(int a, int b, int c) => cells
    ..add(a)
    ..add(b)
    ..add(c);
}
