import 'dart:math' as math;
import 'dart:ui' show PictureRecorder;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/squircle.dart';

// Points along [path], and the way it goes at each.
List<(Offset, Offset)> _along(Path path, double every) => [
  for (final metric in path.computeMetrics())
    for (var i = 0; i * every < metric.length; i++)
      if (metric.getTangentForOffset(i * every) case final at?)
        (at.position, at.vector),
];

// How far the farthest point of [path] is from [other].
double _apart(Path path, Path other) {
  final line = [for (final (at, _) in _along(other, .2)) at];
  var most = 0.0;
  for (final (at, _) in _along(path, 1)) {
    var least = double.infinity;
    for (var i = 0; i < line.length; i++) {
      final a = line[i], way = line[(i + 1) % line.length] - a, to = at - a;
      final long = way.distanceSquared,
          t = long == 0
              ? 0.0
              : ((to.dx * way.dx + to.dy * way.dy) / long).clamp(0.0, 1.0);
      least = math.min(least, (way * t - to).distanceSquared);
    }
    most = math.max(most, least);
  }
  return math.sqrt(most);
}

RSuperellipse _box(double wide, double high, double corner) =>
    RSuperellipse.fromRectAndRadius(
      Rect.fromLTWH(0, 0, wide, high),
      Radius.circular(corner),
    );

void main() {
  final own = Squircle.own, round = Squircle.round;
  void browser() {
    Squircle.own = true;
    Squircle.round = true;
  }

  tearDown(() {
    Squircle.own = own;
    Squircle.round = round;
  });

  // A button, a field, a card, a menu, a sheet and a page, and corners of their own.
  final boxes = {
    'a small mark': _box(18, 18, 5),
    'a button': _box(120, 44, 12),
    'a capsule': _box(180, 50, 25),
    'a circle': _box(44, 44, 22),
    'a card': _box(361, 140, 26),
    'a menu': _box(250, 308, 34),
    'a sheet': _box(386, 640, 38),
    'a page': _box(402, 874, 62),
    'corners of their own': RSuperellipse.fromLTRBAndCorners(
      0,
      0,
      220,
      120,
      topLeft: const Radius.circular(40),
      topRight: const Radius.circular(12),
      bottomLeft: const Radius.circular(4),
    ),
    'oval corners': RSuperellipse.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 200, 90),
      const Radius.elliptical(40, 24),
    ),
  };

  for (final MapEntry(key: name, value: box) in boxes.entries) {
    test('squircle: $name has the outline Flutter gives it', () {
      browser();
      final flutters = Path()..addRSuperellipse(box), it = Squircle.path(box);
      expect(_apart(it, flutters), lessThan(.06));
      expect(_apart(flutters, it), lessThan(.06));
      final a = it.getBounds(), b = flutters.getBounds();
      for (final (x, y) in [
        (a.left, b.left),
        (a.top, b.top),
        (a.right, b.right),
        (a.bottom, b.bottom),
      ]) {
        expect(x, moreOrLessEquals(y, epsilon: .06));
      }
    });

    // Skia fills an outline on the graphics chip only if it does.
    test('squircle: $name turns one way all along', () {
      browser();
      final ways = [
        for (final (_, way) in _along(Squircle.path(box), .05)) way,
      ];
      var turned = 0.0;
      for (var i = 0; i < ways.length; i++) {
        final a = ways[i], b = ways[(i + 1) % ways.length];
        final turn = math.atan2(
          a.dx * b.dy - a.dy * b.dx,
          a.dx * b.dx + a.dy * b.dy,
        );
        expect(turn, greaterThan(-1e-4), reason: 'at point $i');
        turned += turn;
      }
      expect(turned, moreOrLessEquals(2 * math.pi, epsilon: .02));
    });
  }

  test('squircle: what is cut comes little past the corner', () {
    for (final (wide, high, corner) in [
      (361.0, 140.0, 26.0),
      (386.0, 640.0, 38.0),
      (402.0, 874.0, 62.0),
    ]) {
      final box = _box(wide, high, corner);
      browser();
      final cut = _apart(
        Path()..addRRect(Squircle.rounded(box)),
        Path()..addRSuperellipse(box),
      );
      expect(cut, lessThan(corner / 60 + .06), reason: '$corner');
    }
  });

  test('squircle: apps for phones and desktops have Flutter\'s own', () {
    expect((Squircle.own, Squircle.round), (false, false));
    const box = Rect.fromLTWH(0, 0, 200, 90);
    const corners = BorderRadius.all(Radius.circular(20));
    final flutters = const RoundedSuperellipseBorder(borderRadius: corners)
        .getOuterPath(box);
    final it = const SquircleBorder(borderRadius: corners).getOuterPath(box);
    expect(_apart(it, flutters), 0);
    expect(_apart(Squircle.path(corners.toRSuperellipse(box)), flutters), 0);
  });

  test('squircle: a border stays one as it changes', () {
    const a = SquircleBorder(
          side: BorderSide(),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        b = SquircleBorder(borderRadius: BorderRadius.all(Radius.circular(20)));
    expect(ShapeBorder.lerp(a, b, .5), isA<SquircleBorder>());
    expect(a.scale(2), isA<SquircleBorder>());
    expect(a.copyWith(side: BorderSide.none), isA<SquircleBorder>());
    expect(
      a.copyWith(side: BorderSide.none).borderRadius,
      const BorderRadius.all(Radius.circular(8)),
    );
  });

  test('squircle: a shape an app gives is drawn as one, others stay', () {
    const theirs = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    );
    expect(SquircleBorder.of(theirs), isA<SquircleBorder>());
    expect(
      (SquircleBorder.of(theirs) as SquircleBorder).borderRadius,
      theirs.borderRadius,
    );
    const other = StadiumBorder();
    expect(SquircleBorder.of(other), same(other));
  });

  // How full each pixel is, of 255. Skia tells quarters of a pixel apart along a flat edge, so one may change by that much though the outline is but
  // a twentieth of a point off.
  Future<List<int>> filled(void Function(Canvas canvas) draw) async {
    final rec = PictureRecorder();
    draw(Canvas(rec));
    final picture = rec.endRecording(),
        image = await picture.toImage(200, 120),
        data = (await image.toByteData())!.buffer.asUint8List();
    image.dispose();
    picture.dispose();
    return [for (var i = 3; i < data.length; i += 4) data[i]];
  }

  test('squircle: it paints and cuts what Flutter\'s outline does', () async {
    browser();
    final box = _box(200, 120, 26),
        flutters = Path()..addRSuperellipse(box),
        ink = Paint()..color = const Color(0xFFCC3366);
    (int, int) off(List<int> a, List<int> b) {
      var most = 0, many = 0;
      for (var i = 0; i < a.length; i++) {
        final d = (a[i] - b[i]).abs();
        most = math.max(most, d);
        if (d > 20) many++;
      }
      return (most, many);
    }

    final it = await filled((c) => c.drawPath(flutters, ink));
    final (most, many) = off(
      it,
      await filled((c) => Squircle.draw(c, box, ink)),
    );
    expect(most, lessThan(70));
    expect(many, lessThan(40));
    // What is cut comes past the middle of a corner, by less than half a point.
    final (further, more) = off(
      it,
      await filled((c) {
        Squircle.cut(c, box);
        c.drawPaint(ink);
      }),
    );
    expect(further, lessThan(130));
    expect(more, lessThan(8 * 26));
  });
}
