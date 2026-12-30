import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// A shape in art pixels: row `y` is filled from `starts[y]` up to, but not
/// including, `ends[y]`.
///
/// Draw its [fill], its [outline] or its [bevel] on a [PixelCanvas].
///
/// ```dart
/// final key = PixelShape.box(40, 16, PixelCorners.medium);
/// canvas.shape(key, face);
/// canvas.runs(key.outline(), edge);
/// ```
///
/// {@category Grid}
@immutable
class PixelShape {
  /// A shape [width] by [height] art pixels large, filled from [starts] to
  /// [ends] in each row.
  PixelShape(this.width, this.height, List<int> starts, List<int> ends)
    : assert(starts.length == height && ends.length == height),
      starts = List.unmodifiable(starts),
      ends = List.unmodifiable(ends);

  /// A box [width] by [height] art pixels large, with four equal corners.
  ///
  /// [corner] says how many pixels are left out at the ends of the first rows:
  /// `[2, 1]` leaves out two in the first row and one in the second.
  /// [PixelCorners] has the ones Pixel uses.
  factory PixelShape.box(int width, int height, [List<int> corner = const []]) {
    final h = math.max(height, 0), w = math.max(width, 0);
    final a = List<int>.filled(h, 0);
    final b = List<int>.filled(h, w);
    final half = (h + 1) ~/ 2;
    for (var i = 0; i < corner.length && i < half; i++) {
      final c = math.min(corner[i], math.max(0, (w - 2) ~/ 2));
      a[i] = c;
      b[i] = w - c;
      a[h - 1 - i] = c;
      b[h - 1 - i] = w - c;
    }
    return PixelShape(w, h, a, b);
  }

  /// The width in art pixels.
  final int width;

  /// The height in art pixels.
  final int height;

  /// The first pixel of each row.
  final List<int> starts;

  /// The end of each row: one after its last pixel.
  final List<int> ends;

  /// Whether the pixel at [x], [y] is inside.
  bool contains(int x, int y) =>
      y >= 0 && y < height && x >= starts[y] && x < ends[y];

  bool _empty(int y) => y < 0 || y >= height || starts[y] >= ends[y];

  /// The shape without the pixels at its edge.
  PixelShape erode() {
    final a = List<int>.filled(height, 1), b = List<int>.filled(height, 0);
    for (var y = 1; y < height - 1; y++) {
      a[y] = math.max(starts[y] + 1, math.max(starts[y - 1], starts[y + 1]));
      b[y] = math.min(ends[y] - 1, math.min(ends[y - 1], ends[y + 1]));
    }
    return PixelShape(width, height, a, b);
  }

  /// The shape made smaller by [n] pixels on every side.
  PixelShape inset(int n) {
    var s = this;
    for (var i = 0; i < n; i++) {
      s = s.erode();
    }
    return s;
  }

  /// Only the rows from [from] up to, but not including, [to].
  PixelShape rows(int from, int to) => PixelShape(
    width,
    height,
    [for (var y = 0; y < height; y++) y >= from && y < to ? starts[y] : 1],
    [for (var y = 0; y < height; y++) y >= from && y < to ? ends[y] : 0],
  );

  /// All its pixels.
  PixelRuns fill() {
    final r = PixelRuns(height);
    for (var y = 0; y < height; y++) {
      if (!_empty(y)) r.add(y, starts[y], ends[y]);
    }
    return r;
  }

  /// The pixels with none above them.
  PixelRuns top() {
    final r = PixelRuns(height);
    for (var y = 0; y < height; y++) {
      if (_empty(y)) continue;
      if (_empty(y - 1)) {
        r.add(y, starts[y], ends[y]);
      } else {
        r
          ..add(y, starts[y], math.min(ends[y], starts[y - 1]))
          ..add(y, math.max(starts[y], ends[y - 1]), ends[y]);
      }
    }
    return r;
  }

  /// The pixels with none below them.
  PixelRuns bottom() {
    final r = PixelRuns(height);
    for (var y = 0; y < height; y++) {
      if (_empty(y)) continue;
      if (_empty(y + 1)) {
        r.add(y, starts[y], ends[y]);
      } else {
        r
          ..add(y, starts[y], math.min(ends[y], starts[y + 1]))
          ..add(y, math.max(starts[y], ends[y + 1]), ends[y]);
      }
    }
    return r;
  }

  /// The first pixel of every row.
  PixelRuns left() {
    final r = PixelRuns(height);
    for (var y = 0; y < height; y++) {
      if (!_empty(y)) r.add(y, starts[y], starts[y] + 1);
    }
    return r;
  }

  /// The last pixel of every row.
  PixelRuns right() {
    final r = PixelRuns(height);
    for (var y = 0; y < height; y++) {
      if (!_empty(y)) r.add(y, ends[y] - 1, ends[y]);
    }
    return r;
  }

  /// The pixels at its edge.
  PixelRuns outline() => top()
    ..addAll(bottom())
    ..addAll(left())
    ..addAll(right());

  /// The edges that make a surface look raised: the light ones at the top and
  /// the start, the dark ones at the bottom and the end.
  (PixelRuns light, PixelRuns shade) bevel({required bool rtl}) {
    final light = top()..addAll(rtl ? right() : left());
    final shade = bottom()..addAll(rtl ? left() : right());
    return (light, shade.subtract(light));
  }
}

/// Rows of filled pixels, which [PixelCanvas.runs] draws.
///
/// {@category Grid}
class PixelRuns {
  /// No pixels yet, in [height] rows.
  PixelRuns(this.height) : _rows = List.generate(height, (_) => <int>[]);

  /// The number of rows.
  final int height;
  final List<List<int>> _rows;

  /// Adds the pixels from [start] up to, but not including, [end] in row [y].
  void add(int y, int start, int end) {
    if (y < 0 || y >= height || end <= start) return;
    _rows[y]
      ..add(start)
      ..add(end);
  }

  /// Adds the pixels of [other].
  void addAll(PixelRuns other) {
    for (var y = 0; y < math.min(height, other.height); y++) {
      _rows[y].addAll(other._rows[y]);
    }
  }

  static List<int> _normal(List<int> row) {
    final pairs = <(int, int)>[
      for (var i = 0; i < row.length; i += 2) (row[i], row[i + 1]),
    ]..sort((p, q) => p.$1.compareTo(q.$1));
    final out = <int>[];
    for (final (x0, x1) in pairs) {
      if (out.isNotEmpty && x0 <= out.last) {
        out.last = math.max(out.last, x1);
      } else {
        out
          ..add(x0)
          ..add(x1);
      }
    }
    return out;
  }

  /// These pixels without those of [other].
  PixelRuns subtract(PixelRuns other) {
    final r = PixelRuns(height);
    for (var y = 0; y < height; y++) {
      final mine = _normal(_rows[y]);
      final cut = y < other.height ? _normal(other._rows[y]) : const <int>[];
      for (var i = 0; i < mine.length; i += 2) {
        var segments = <(int, int)>[(mine[i], mine[i + 1])];
        for (var j = 0; j < cut.length; j += 2) {
          final c0 = cut[j], c1 = cut[j + 1];
          segments = [
            for (final (s0, s1) in segments) ...[
              if (c1 <= s0 || c0 >= s1)
                (s0, s1)
              else ...[
                if (c0 > s0) (s0, c0),
                if (c1 < s1) (c1, s1),
              ],
            ],
          ];
        }
        for (final (s0, s1) in segments) {
          r.add(y, s0, s1);
        }
      }
    }
    return r;
  }

  /// The pixels as rectangles: x, y, width and height.
  List<(int, int, int, int)> rects() {
    final out = <(int, int, int, int)>[];
    List<int>? previous;
    final open = <int, int>{};
    for (var y = 0; y < height; y++) {
      final row = _normal(_rows[y]);
      final same = previous != null && listEquals(previous, row);
      if (!same) open.clear();
      for (var i = 0; i < row.length; i += 2) {
        final key = row[i] << 20 | (row[i + 1] & 0xfffff);
        final index = open[key];
        if (same && index != null) {
          final r = out[index];
          out[index] = (r.$1, r.$2, r.$3, r.$4 + 1);
        } else {
          open[key] = out.length;
          out.add((row[i], y, row[i + 1] - row[i], 1));
        }
      }
      previous = row;
    }
    return out;
  }
}

/// The corners Pixel uses, for [PixelShape.box].
///
/// {@category Grid}
abstract final class PixelCorners {
  /// A square corner.
  static const List<int> none = [];

  /// One step, for chips, small buttons and checkboxes.
  static const List<int> small = [1];

  /// Two steps, for buttons, fields and tabs.
  static const List<int> medium = [2, 1];

  /// Three steps, for cards, dialogs and round controls.
  static const List<int> large = [3, 1, 1];

  /// The corners of a circle [size] art pixels wide.
  static List<int> circle(int size) {
    final r = size / 2;
    final out = <int>[];
    for (var y = 0; y < size ~/ 2; y++) {
      final dy = r - y - 0.5;
      final half = math.sqrt(math.max(0, r * r - dy * dy));
      final inset = (r - half).round();
      if (inset <= 0) break;
      out.add(inset);
    }
    return out;
  }
}
