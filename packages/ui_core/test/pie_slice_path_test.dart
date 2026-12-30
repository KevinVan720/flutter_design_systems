// The outline of a pie's slice: its own share of the pie, or half a gap inside it, so
// that two slices stand as far apart at the rim as at the middle.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _centre = Offset(100, 100);

RawPieChartDetails _pie(List<double> sweeps, {double hole = 0, int way = 1}) {
  var at = -math.pi / 2;
  return RawPieChartDetails(
    size: const Size(200, 200),
    centre: _centre,
    radius: 80,
    holeRadius: hole,
    slices: [
      for (final sweep in sweeps)
        RawPieSliceDetails(
          label: '',
          value: 1,
          share: sweep / (2 * math.pi),
          startAngle: (at += way * sweep) - way * sweep,
          sweepAngle: way * sweep,
        ),
    ],
    active: null,
    activePosition: null,
    activeBy: null,
    states: const {},
  );
}

// How wide the bare strip along the side at [angle] is, [far] from the centre.
double _strip(List<Path> slices, double angle, double far) {
  final on = _centre + Offset.fromDirection(angle, far);
  final across = Offset.fromDirection(angle + math.pi / 2);
  var bare = 0;
  for (var d = -5.0; d <= 5; d += 0.05) {
    if (!slices.any((path) => path.contains(on + across * d))) bare++;
  }
  return bare * 0.05;
}

void main() {
  for (final way in [1, -1]) {
    for (final hole in [0.0, 40.0]) {
      test('a gap is as wide at the rim as further in, hole $hole, $way', () {
        final pie = _pie([2, 1.2, 2 * math.pi - 3.2], hole: hole, way: way);
        final paths = [for (final s in pie.slices) pie.slicePath(s, gap: 3)];
        for (final slice in pie.slices) {
          for (final far in [46.0, 60.0, 75.0]) {
            expect(_strip(paths, slice.startAngle, far), closeTo(3, 0.12));
          }
        }
        for (final (i, slice) in pie.slices.indexed) {
          final middle = Offset.fromDirection(slice.midAngle);
          expect(paths[i].contains(_centre + middle * 78), isTrue);
          expect(paths[i].contains(_centre + middle * 79), isFalse);
          expect(paths[i].contains(_centre + middle * 42), isTrue);
          expect(paths[i].contains(_centre + middle * 41), hole == 0);
        }
      });
    }
  }

  test('without a gap the slices fill the pie', () {
    final pie = _pie([1, 2, 2 * math.pi - 3]);
    final paths = [for (final s in pie.slices) pie.slicePath(s)];
    for (var a = 0.05; a < 2 * math.pi; a += 0.1) {
      final at = _centre + Offset.fromDirection(a, 50);
      expect(paths.where((path) => path.contains(at)), hasLength(1));
    }
  });

  test('one that is the whole pie has no side', () {
    for (final hole in [0.0, 40.0]) {
      final pie = _pie([2 * math.pi], hole: hole);
      final path = pie.slicePath(pie.slices.single, gap: 4);
      for (var a = -math.pi / 2; a < math.pi; a += 0.05) {
        expect(path.contains(_centre + Offset.fromDirection(a, 60)), isTrue);
      }
      expect(path.contains(_centre), hole == 0);
    }
  });

  test('one thinner than the gap is gone, and a picked one stands out', () {
    final pie = _pie([0.01, 1, 2 * math.pi - 1.01]);
    expect(pie.slicePath(pie.slices.first, gap: 2).getBounds(), Rect.zero);
    final still = pie.slicePath(pie.slices[1]).getBounds().center;
    final moved = pie.slicePath(pie.slices[1], out: 6).getBounds().center;
    expect((moved - still).distance, closeTo(6, 0.01));
    expect((moved - still).direction, closeTo(pie.slices[1].midAngle, 0.01));
  });
}
