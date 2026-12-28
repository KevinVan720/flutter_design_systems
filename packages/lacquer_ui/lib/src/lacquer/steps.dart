// A stepped outline as the rectangles it is made of.
//
// Without WebAssembly Flutter's web engine draws an outline that is no plain or
// round box on the processor, and hands it to the graphics card as a picture as
// large as the outline: again for each place a scroll takes it to, and in every
// frame while only a part of it is in view. A rectangle the graphics card draws
// by itself. So what is filled or drawn along steps goes to it as rectangles.
// They lie over each other, so they are for an opaque colour alone.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The rectangles that cover what the closed outline through [corners] holds;
/// null when one of its edges slants. Each is as wide as the outline is at one of
/// its steps, and as high as it is that wide.
List<Rect>? lacquerFillRects(List<Offset> corners) {
  final edges = _edges(corners, closed: true);
  if (edges == null) return null;
  final ys = {for (final p in corners) p.dy}.toList()..sort();
  final bands = <Rect>[];
  for (var i = 0; i + 1 < ys.length; i++) {
    final middle = (ys[i] + ys[i + 1]) / 2;
    var left = double.infinity, right = double.negativeInfinity;
    for (final (a, b) in edges) {
      if (a.dx != b.dx) continue;
      if (math.min(a.dy, b.dy) > middle || math.max(a.dy, b.dy) < middle) {
        continue;
      }
      left = math.min(left, a.dx);
      right = math.max(right, a.dx);
    }
    if (left < right) bands.add(Rect.fromLTRB(left, ys[i], right, ys[i + 1]));
  }
  final rects = <Rect>{};
  for (final (i, band) in bands.indexed) {
    var top = i, foot = i;
    bool holds(Rect other) =>
        other.left <= band.left && other.right >= band.right;
    while (top > 0 && holds(bands[top - 1])) {
      top--;
    }
    while (foot + 1 < bands.length && holds(bands[foot + 1])) {
      foot++;
    }
    rects.add(
      Rect.fromLTRB(band.left, bands[top].top, band.right, bands[foot].bottom),
    );
  }
  return rects.toList();
}

/// The rectangles of a line [width] wide along [corners], its joins square; null
/// when it slants anywhere. An open line ends at its first and its last corner.
///
/// At a join what runs across is as long as the join; what runs down ends in its
/// middle, so that no edge is drawn twice.
List<Rect>? lacquerLineRects(
  List<Offset> corners,
  double width, {
  required bool closed,
}) {
  final edges = _edges(corners, closed: closed);
  if (edges == null) return null;
  final half = width / 2;
  return [
    for (final (i, (a, b)) in edges.indexed)
      if (a.dx == b.dx)
        Rect.fromLTRB(
          a.dx - half,
          math.min(a.dy, b.dy),
          a.dx + half,
          math.max(a.dy, b.dy),
        )
      else
        Rect.fromPoints(
          a + Offset(!closed && i == 0 ? 0 : (a.dx - b.dx).sign * half, -half),
          b +
              Offset(
                !closed && i == edges.length - 1
                    ? 0
                    : (b.dx - a.dx).sign * half,
                half,
              ),
        ),
  ];
}

// The edges from corner to corner, those without a length left out; null when
// one slants.
List<(Offset, Offset)>? _edges(List<Offset> corners, {required bool closed}) {
  final edges = <(Offset, Offset)>[];
  for (var i = 0; i + (closed ? 0 : 1) < corners.length; i++) {
    final a = corners[i], b = corners[(i + 1) % corners.length];
    if (a == b) continue;
    if (a.dx != b.dx && a.dy != b.dy) return null;
    edges.add((a, b));
  }
  return edges;
}
