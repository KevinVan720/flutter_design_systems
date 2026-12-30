/// The shapes of the pieces in a pie chart.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The shape of a piece in a pie chart: where it begins ([start]) and how far
/// it reaches ([sweep]), in radians as for [Canvas.drawArc], and its corners.
@immutable
class ClaySliceShape {
  /// A piece with the given angles and corners.
  const ClaySliceShape({
    required this.start,
    required this.sweep,
    required this.outerCorner,
    required this.innerCorner,
  });

  /// The angle at which it begins.
  final double start;

  /// How far it reaches, clockwise, from 0 to 2π.
  final double sweep;

  /// The corner radius at the outer edge.
  final double outerCorner;

  /// The corner radius at the inner edge.
  final double innerCorner;

  /// The angle of its middle.
  double get mid => start + sweep / 2;

  /// Whether it is the whole ring.
  bool get whole => sweep >= 2 * math.pi - 1e-6;

  /// The outline round [centre], from the radius [inner] to the radius [outer].
  Path path(Offset centre, double outer, double inner) {
    Offset at(double angle, double radius) =>
        centre + Offset(math.cos(angle), math.sin(angle)) * radius;
    if (whole) {
      return Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: centre, radius: outer))
        ..addOval(Rect.fromCircle(center: centre, radius: inner));
    }
    final a0 = start;
    final a1 = start + sweep;
    final ro = outerCorner;
    final ri = inner > 0 ? innerCorner : 0.0;
    // Each corner is a circle touching the radial edge and the rim.
    final dOut = ro > 0 ? math.asin(ro / (outer - ro)) : 0.0;
    final dIn = ri > 0 ? math.asin(ri / (inner + ri)) : 0.0;
    final edgeOut = ro > 0 ? (outer - ro) * math.cos(dOut) : outer;
    final edgeIn = ri > 0 ? (inner + ri) * math.cos(dIn) : inner;
    final outerRect = Rect.fromCircle(center: centre, radius: outer);
    final innerRect = Rect.fromCircle(center: centre, radius: inner);
    final path = Path()
      ..moveTo(at(a0, edgeIn).dx, at(a0, edgeIn).dy)
      ..lineTo(at(a0, edgeOut).dx, at(a0, edgeOut).dy);
    if (ro > 0) {
      path.arcToPoint(at(a0 + dOut, outer), radius: Radius.circular(ro));
    }
    path.arcTo(outerRect, a0 + dOut, sweep - 2 * dOut, false);
    if (ro > 0) {
      path.arcToPoint(at(a1, edgeOut), radius: Radius.circular(ro));
    }
    path.lineTo(at(a1, edgeIn).dx, at(a1, edgeIn).dy);
    if (inner > 0) {
      if (ri > 0) {
        path.arcToPoint(at(a1 - dIn, inner), radius: Radius.circular(ri));
      }
      path.arcTo(innerRect, a1 - dIn, -(sweep - 2 * dIn), false);
      if (ri > 0) {
        path.arcToPoint(at(a0, edgeIn), radius: Radius.circular(ri));
      }
    }
    return path..close();
  }

  /// The area from the radius [inner] to the radius [outer].
  double area(double outer, double inner) {
    final ring = (outer * outer - inner * inner) / 2;
    if (whole) return 2 * math.pi * ring;
    return sweep * ring -
        2 * claySliceCornerLoss(outer, inner, outerCorner, innerCorner);
  }

  /// This piece mirrored, for a right-to-left language.
  ClaySliceShape mirrored() => ClaySliceShape(
    start: math.pi - start - sweep,
    sweep: sweep,
    outerCorner: outerCorner,
    innerCorner: innerCorner,
  );

  @override
  bool operator ==(Object other) =>
      other is ClaySliceShape &&
      other.start == start &&
      other.sweep == sweep &&
      other.outerCorner == outerCorner &&
      other.innerCorner == innerCorner;

  @override
  int get hashCode => Object.hash(start, sweep, outerCorner, innerCorner);

  @override
  String toString() =>
      'ClaySliceShape(${start.toStringAsFixed(4)}, '
      '${sweep.toStringAsFixed(4)}, ${outerCorner.toStringAsFixed(2)}, '
      '${innerCorner.toStringAsFixed(2)})';
}

/// How much of its area a piece loses at one end through its round corners.
double claySliceCornerLoss(
  double outer,
  double inner,
  double outerCorner,
  double innerCorner,
) {
  var loss = 0.0;
  final ro = outerCorner;
  if (ro > 0) {
    final d = math.asin(ro / (outer - ro));
    loss +=
        d * outer * outer / 2 -
        ro * (outer - ro) * math.cos(d) / 2 -
        (math.pi / 2 + d) * ro * ro / 2;
  }
  final ri = innerCorner;
  if (ri > 0 && inner > 0) {
    final d = math.asin(ri / (inner + ri));
    loss +=
        ri * (inner + ri) * math.cos(d) / 2 -
        d * inner * inner / 2 -
        (math.pi / 2 - d) * ri * ri / 2;
  }
  return loss;
}

/// The corner radius of a piece: [corner], or less for a very small piece.
double claySliceCorner(double sweep, double ringRadius, double corner) {
  if (corner <= 0 || ringRadius <= 0) return 0;
  final run = sweep * ringRadius;
  return corner * ((run - corner) / (2 * corner)).clamp(0.0, 1.0);
}

/// The pieces for [values], each 0 or more, clockwise from the top, or the
/// other way round if [mirrored]. There is a [gap] between them, and the area
/// of each is in proportion to its value. A value of 0 gives null.
List<ClaySliceShape?> claySliceShapes(
  List<double> values, {
  required double outer,
  required double inner,
  double gap = 4,
  double? corner,
  bool mirrored = false,
}) {
  final v = [for (final x in values) x.isFinite ? math.max(0.0, x) : 0.0];
  final total = v.fold(0.0, (a, b) => a + b);
  if (total <= 0 || outer <= inner) return List.filled(v.length, null);
  const tau = 2 * math.pi;
  final band = outer - inner;
  final maxCorner = math.min(corner ?? band * 0.3, band / 3);
  final ring = (outer * outer - inner * inner) / 2;
  // The gap as an angle at the ring's middle.
  final g = gap / ((outer + inner) / 2);
  final shares = [for (final x in v) x / total];
  // How much of a gap and a round end each piece has: none as it shrinks to
  // nothing, none as it comes to hold the whole ring.
  double ramp(double x) => x.clamp(0.0, 1.0);
  final open = [
    for (final s in shares)
      g <= 0 ? 0.0 : ramp(s * tau / (2 * g)) * ramp((1 - s) * tau / (2 * g)),
  ];
  final halves = [for (final o in open) g / 2 * o];
  final gaps = halves.fold(0.0, (a, h) => a + 2 * h);
  final corners = <(double, double)>[];
  final losses = <double>[];
  for (final s in shares) {
    final rough = s * (tau - gaps);
    final closing = ramp((1 - s) * tau / (2 * math.max(g, 1e-9)));
    var ro = claySliceCorner(rough, outer, maxCorner) * closing;
    var ri = inner > 0
        ? claySliceCorner(rough, inner, maxCorner) * closing
        : 0.0;
    // Never more than the piece can hold.
    final half = math.sin(math.min(rough / 2, math.pi / 2));
    ro = math.min(ro, outer * half / (1 + half));
    if (half < 1) ri = math.min(ri, inner * half / (1 - half));
    corners.add((ro, ri));
    losses.add(2 * claySliceCornerLoss(outer, inner, ro, ri));
  }
  final clay = ring * (tau - gaps) - losses.fold(0.0, (a, b) => a + b);
  final shapes = <ClaySliceShape?>[];
  var at = -math.pi / 2;
  for (final (i, s) in shares.indexed) {
    final sweep = (s * clay + losses[i]) / ring;
    at += halves[i];
    if (s <= 0 || sweep <= 1e-9) {
      shapes.add(null);
    } else {
      final shape = ClaySliceShape(
        start: at,
        sweep: math.min(sweep, tau),
        outerCorner: corners[i].$1,
        innerCorner: corners[i].$2,
      );
      shapes.add(mirrored ? shape.mirrored() : shape);
    }
    at += sweep + halves[i];
  }
  return shapes;
}
