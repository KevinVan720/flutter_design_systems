// The soft shadows look as a blur draws them, and need none: a blur, and a
// layer, cost a frame several passes on the web each.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _side = 240;
const _ratio = 2.0;
const _black = Color(0xFF000000);

/// How dark each pixel is, 0 to 255, once [paint] has drawn on white.
Future<Float32List> _drawn(void Function(Canvas canvas) paint) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(_ratio)
    ..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  paint(canvas);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(_side, _side);
  final data = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  return Float32List.fromList([
    for (var i = 0; i < data.lengthInBytes; i += 4) 255.0 - data.getUint8(i),
  ]);
}

/// [box] in black, blurred by a normal curve, worked out pixel by pixel.
Float32List _blurred(RRect box, double sigma) => _soft(box.contains, sigma);

/// The same of whatever holds the points [within] says.
Float32List _soft(bool Function(Offset at) within, double sigma) {
  // The engine's own drawing of a round corner is up to a quarter of a pixel
  // small, which a shadow as sharp as this would show.
  const parts = 4;
  var from = Float32List(_side * _side);
  for (var y = 0; y < _side * parts; y++) {
    for (var x = 0; x < _side * parts; x++) {
      final at = Offset(x + 0.5, y + 0.5) / (parts * _ratio);
      if (within(at)) {
        from[y ~/ parts * _side + x ~/ parts] += 255 / (parts * parts);
      }
    }
  }
  final soft = sigma * _ratio, reach = (4 * soft).ceil();
  final curve = [
    for (var i = -reach; i <= reach; i++) math.exp(-i * i / (2 * soft * soft)),
  ];
  final all = curve.reduce((a, b) => a + b);
  for (final step in [1, _side]) {
    final to = Float32List(from.length);
    for (var y = 0; y < _side; y++) {
      for (var x = 0; x < _side; x++) {
        var sum = 0.0;
        for (var i = -reach; i <= reach; i++) {
          final at = (step == 1 ? x : y) + i;
          if (at < 0 || at >= _side) continue;
          sum += from[y * _side + x + i * step] * curve[i + reach];
        }
        to[y * _side + x] = sum / all;
      }
    }
    from = to;
  }
  return from;
}

/// How far the two are apart at most, where [where] says to look.
///
/// Eight pixels may be further off: the engine tests run on, which draws
/// without a graphics chip, fills a pixel three times when a corner of the net
/// lies on its very middle.
double _apart(Float32List a, Float32List b, [bool Function(int i)? where]) {
  final all = [
    for (var i = 0; i < a.length; i++)
      if (where == null || where(i)) (a[i] - b[i]).abs(),
  ]..sort();
  return all[all.length - 9];
}

RRect _box(double width, double height, Radius radius) =>
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: const Offset(_side / _ratio / 2, _side / _ratio / 2),
        width: width,
        height: height,
      ),
      radius,
    );

final _boxes = {
  'a key': _box(24, 24, const Radius.circular(6)),
  'a pill': _box(70, 14, const Radius.circular(7)),
  'a circle': _box(40, 40, const Radius.circular(20)),
  'a card': _box(90, 80, const Radius.circular(12)),
  'a square': _box(50, 40, Radius.zero),
  'an oval corner': _box(60, 50, const Radius.elliptical(20, 10)),
  'the first of a group': RRect.fromRectAndCorners(
    const Rect.fromLTWH(20, 40, 80, 30),
    topLeft: const Radius.circular(14),
    topRight: const Radius.circular(14),
    bottomLeft: const Radius.circular(3),
  ),
  'a leaf': RRect.fromRectAndCorners(
    const Rect.fromLTWH(20, 40, 80, 30),
    topLeft: const Radius.circular(24),
    bottomRight: const Radius.circular(24),
  ),
};

const _round = BorderRadius.all(Radius.circular(16));

const _shapes = <String, ShapeBorder>{
  'continuous corners': RawCornerBorder(
    style: RawCornerStyle.continuous,
    borderRadius: _round,
  ),
  'cut corners': RawCornerBorder(
    style: RawCornerStyle.bevel,
    borderRadius: BorderRadiusDirectional.only(topStart: Radius.circular(20)),
  ),
  'notches': RawCornerBorder(style: RawCornerStyle.notch, borderRadius: _round),
  'steps': RawCornerBorder(style: RawCornerStyle.step, borderRadius: _round),
  "Flutter's superellipse": RoundedSuperellipseBorder(borderRadius: _round),
  'a star': StarBorder(points: 6, innerRadiusRatio: 0.5),
};

/// [shape], [by] inside its box.
@immutable
class _Within extends ShapeBorder {
  const _Within(this.shape, this.by);

  final ShapeBorder shape;
  final double by;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      shape.getOuterPath(rect.deflate(by), textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is _Within && other.shape == shape && other.by == by;

  @override
  int get hashCode => Object.hash(shape, by);
}

void main() {
  for (final MapEntry(key: name, value: box) in _boxes.entries) {
    for (final sigma in [0.8, 2.2, 6.0]) {
      test('$name has the shadow a blur of $sigma gives it', () async {
        final right = _blurred(box, sigma);
        final round = await _drawn(
          (canvas) => paintSoftShadow(canvas, box, color: _black, sigma: sigma),
        );
        // Of 255. The engine's own blur is up to 15 off.
        expect(_apart(round, right), lessThan(6));
        final inside = await _drawn(
          (canvas) =>
              paintInnerShadow(canvas, box, color: _black, sigma: sigma),
        );
        bool within(int i) => box.outerRect
            .deflate(1 / _ratio)
            .contains(Offset(i % _side + 0.5, i ~/ _side + 0.5) / _ratio);
        expect(
          _apart(
            inside,
            Float32List.fromList([for (final v in right) 255 - v]),
            within,
          ),
          lessThan(6),
        );
        expect(
          _apart(inside, Float32List(right.length), (i) {
            final at = Offset(i % _side + 0.5, i ~/ _side + 0.5) / _ratio;
            return !box.outerRect.inflate(1 / _ratio).contains(at);
          }),
          0,
        );
      });
    }
  }

  test('a wide shadow has no steps', () async {
    final box = _box(60, 60, const Radius.circular(16));
    final right = _blurred(box, 14);
    final soft = await _drawn(
      (canvas) => paintSoftShadow(
        canvas,
        box,
        color: const Color(0x66000000),
        sigma: 14,
      ),
    );
    // No further off than a colour is when it is rounded, twice.
    expect(
      _apart(soft, Float32List.fromList([for (final v in right) v * 0.4])),
      lessThan(2),
    );
  });

  test('moved and spread, as the box would be', () async {
    final box = _box(50, 30, const Radius.circular(8));
    final all = [
      for (final (at, by, spread) in [
        (box, const Offset(3, 5), 2.0),
        (box.inflate(2).shift(const Offset(3, 5)), Offset.zero, 0.0),
      ])
        await _drawn(
          (canvas) => paintSoftShadow(
            canvas,
            at,
            color: _black,
            sigma: 3,
            offset: by,
            spread: spread,
          ),
        ),
    ];
    // Beside each other on the page, they round a pixel here and there differently.
    expect(_apart(all.first, all.last), lessThanOrEqualTo(1));
  });

  for (final MapEntry(key: name, value: box) in _boxes.entries) {
    test('round $name alone, nothing within it', () async {
      for (final (by, spread, sigma) in [
        (Offset.zero, 0.0, 2.2),
        (const Offset(2, 5), 0.0, 6.0),
        (const Offset(0, 4), -3.0, 5.0),
      ]) {
        final right = _blurred(box.inflate(spread).shift(by), sigma);
        final round = await _drawn(
          (canvas) => paintSoftShadow(
            canvas,
            box,
            color: _black,
            sigma: sigma,
            offset: by,
            spread: spread,
            outside: true,
            pixelRatio: _ratio,
          ),
        );
        // Beyond the pixels its edge runs through. These boxes' sides lie
        // between two, so the pixels on either side of them are whole.
        bool Function(int) where(RRect edge, {required bool within}) => (i) {
          final at = Offset(i % _side + 0.5, i ~/ _side + 0.5) / _ratio;
          return edge.contains(at) == within;
        };
        expect(
          _apart(round, right, where(box.inflate(0.3), within: false)),
          lessThan(6),
        );
        expect(
          _apart(
            round,
            Float32List(right.length),
            where(box.deflate(0.3), within: true),
          ),
          0,
        );
      }
    });
  }

  for (final MapEntry(key: name, value: box) in _boxes.entries) {
    test('a line along $name, soft', () async {
      for (final (width, sigma) in [(4.0, 2.0), (1.0, 3.0), (16.0, 2.5)]) {
        final (all, less) = (
          _blurred(box.inflate(width / 2), sigma),
          box.outerRect.shortestSide <= width
              ? Float32List(_side * _side)
              : _blurred(box.deflate(width / 2), sigma),
        );
        final line = await _drawn(
          (canvas) => paintSoftBorder(
            canvas,
            box,
            color: _black,
            width: width,
            sigma: sigma,
          ),
        );
        expect(
          _apart(
            line,
            Float32List.fromList([
              for (var i = 0; i < all.length; i++) all[i] - less[i],
            ]),
          ),
          lessThan(6),
        );
      }
    });
  }

  // Where the engine draws on a processor, as in a test, the side of a triangle may
  // end up in the next one, and a pixel on it is painted twice.
  test('no pixel stands out from the shade it is in', () async {
    const side = 130, large = 9;
    Future<ByteData> drawn(
      void Function(Canvas canvas) paint,
      double ratio,
      Offset at,
      int by,
    ) async {
      final recorder = ui.PictureRecorder();
      paint(
        Canvas(recorder)
          ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
          ..scale(ratio * by)
          ..translate(at.dx, at.dy),
      );
      final picture = recorder.endRecording();
      final image = picture.toImageSync(side * by, side * by);
      final data = (await image.toByteData())!;
      image.dispose();
      picture.dispose();
      return data;
    }

    const offset = Offset(1, 2);
    for (final (ratio, at) in const [
      (1.0, Offset(10, 10)),
      (1.0, Offset(10.25, 9.75)),
      (1.0, Offset(10.31, 9.83)),
      (3.0, Offset(10, 10)),
    ]) {
      for (final size in const [Size(100, 10), Size(41, 41)]) {
        for (final sigma in const [1.0, 3.0]) {
          final box = RRect.fromRectAndRadius(
            Offset.zero & (size / ratio),
            Radius.circular(math.min(12, size.height / 2) / ratio),
          );
          for (final (name, paint) in <(String, void Function(Canvas))>[
            (
              'a shadow',
              (canvas) => paintSoftShadow(
                canvas,
                box,
                color: _black,
                sigma: sigma,
                offset: offset,
              ),
            ),
            (
              'a shade inside',
              (canvas) => paintInnerShadow(
                canvas,
                box,
                color: _black,
                sigma: sigma,
                offset: offset,
              ),
            ),
            (
              'a line',
              (canvas) => paintSoftBorder(
                canvas,
                box,
                color: _black,
                width: 2,
                sigma: sigma,
              ),
            ),
          ]) {
            // The same nine times as large, looked at in the same places.
            final one = await drawn(paint, ratio, at, 1);
            final other = await drawn(paint, ratio, at, large);
            final off = <String>[];
            for (var y = 0; y < side; y++) {
              for (var x = 0; x < side; x++) {
                final there =
                    (y * large + large ~/ 2) * side * large +
                    x * large +
                    large ~/ 2;
                final d =
                    one.getUint8((y * side + x) * 4) -
                    other.getUint8(there * 4);
                if (d.abs() > 6) off.add('$x, $y by $d');
              }
            }
            expect(
              off,
              isEmpty,
              reason: '$name of $size, $sigma soft, at $at on $ratio',
            );
          }
        }
      }
    }
  });

  test('corners rounder than the box is high are those of a pill', () async {
    final pill = _box(80, 24, const Radius.circular(12));
    for (final radius in [16.0, 999.0]) {
      final box = _box(80, 24, Radius.circular(radius));
      for (final (name, paint) in <(String, void Function(Canvas, RRect))>[
        (
          'shadow',
          (c, box) => paintSoftShadow(
            c,
            box,
            color: _black,
            sigma: 6,
            offset: const Offset(0, 4),
            spread: -2,
          ),
        ),
        (
          'shadow outside',
          (c, box) => paintSoftShadow(
            c,
            box,
            color: _black,
            sigma: 6,
            offset: const Offset(0, 4),
            outside: true,
          ),
        ),
        (
          'shade inside',
          (c, box) => paintInnerShadow(c, box, color: _black, sigma: 3),
        ),
        (
          'line',
          (c, box) =>
              paintSoftBorder(c, box, color: _black, width: 2, sigma: 2),
        ),
      ]) {
        final right = await _drawn((c) => paint(c, pill));
        expect(right.reduce(math.max), greaterThan(40), reason: name);
        expect(
          _apart(await _drawn((c) => paint(c, box)), right),
          lessThan(1),
          reason: '$name, $radius',
        );
      }
    }
  });

  test('moved towards a corner, one round a box runs out softly', () async {
    for (final MapEntry(key: name, value: box) in {
      'a circle': _box(24, 24, const Radius.circular(12)),
      'a card': _box(50, 40, const Radius.circular(10)),
      'square corners': _box(50, 40, Radius.zero),
    }.entries) {
      for (final by in const [Offset(9, 9), Offset(-7, 8), Offset(0, -9)]) {
        final right = _blurred(box.shift(by), 2.5);
        final round = await _drawn(
          (canvas) => paintSoftShadow(
            canvas,
            box,
            color: _black,
            sigma: 2.5,
            offset: by,
            outside: true,
          ),
        );
        expect(
          _apart(round, right, (i) {
            final at = Offset(i % _side + 0.5, i ~/ _side + 0.5) / _ratio;
            return !box.inflate(1).contains(at);
          }),
          lessThan(4),
          reason: '$name, $by',
        );
      }
    }
  });

  test('a sharp shadow moved far from a large round box is drawn', () async {
    final box = _box(900, 900, const Radius.circular(450));
    final to =
        const Offset(_side / _ratio, _side / _ratio) -
        box.outerRect.bottomRight;
    final moved = await _drawn(
      (canvas) => paintSoftShadow(
        canvas..translate(to.dx + 100, to.dy + 100),
        box,
        color: _black,
        sigma: 0.6,
        offset: const Offset(30, 30),
        outside: true,
      ),
    );
    final cast = box.shift(to + const Offset(130, 130));
    final under = box.shift(to + const Offset(100, 100));
    for (var i = 0; i < moved.length; i++) {
      final at = Offset(i % _side + 0.5, i ~/ _side + 0.5) / _ratio;
      if (cast.deflate(3).contains(at) && !under.inflate(3).contains(at)) {
        expect(moved[i], greaterThan(200), reason: '$at');
      } else if (!cast.inflate(3).contains(at) ||
          under.deflate(3).contains(at)) {
        expect(moved[i], lessThan(50), reason: '$at');
      }
    }
  });

  test('a hard line round a box, and a hard shadow beside it', () async {
    for (final box in _boxes.values) {
      for (final (by, spread) in [
        (Offset.zero, 1.0),
        (const Offset(3, 2), 0.0),
        (const Offset(0, 4), 2.0),
      ]) {
        final round = await _drawn(
          (canvas) => paintSoftShadow(
            canvas,
            box,
            color: _black,
            sigma: 0,
            offset: by,
            spread: spread,
            outside: true,
          ),
        );
        final cast = box.inflate(spread).shift(by);
        for (var i = 0; i < round.length; i++) {
          final at = Offset(i % _side + 0.5, i ~/ _side + 0.5) / _ratio;
          // Beyond the pixels an edge runs through.
          if (box.inflate(0.45).contains(at) !=
                  box.deflate(0.45).contains(at) ||
              cast.inflate(0.45).contains(at) !=
                  cast.deflate(0.45).contains(at)) {
            continue;
          }
          final full = cast.contains(at) && !box.contains(at);
          expect(round[i], closeTo(full ? 255 : 0, 12), reason: '$at $by');
        }
      }
    }
  });

  test('nothing is blurred and nothing drawn in a layer', () {
    final canvas = TestRecordingCanvas();
    for (final box in _boxes.values) {
      paintSoftShadow(canvas, box, color: _black, sigma: 3);
      paintSoftShadow(canvas, box, color: _black, sigma: 3, outside: true);
      paintInnerShadow(canvas, box, color: _black, sigma: 3);
      paintSoftBorder(canvas, box, color: _black, width: 2, sigma: 3);
    }
    for (final shape in _shapes.values) {
      final box = _box(70, 50, Radius.zero);
      const read = TextDirection.ltr;
      paintSoftShadow(
        canvas,
        box,
        shape: shape,
        textDirection: read,
        color: _black,
        sigma: 3,
      );
      paintInnerShadow(
        canvas,
        box,
        shape: shape,
        textDirection: read,
        color: _black,
        sigma: 3,
      );
      paintSoftBorder(
        canvas,
        box,
        shape: shape,
        textDirection: read,
        color: _black,
        width: 2,
        sigma: 3,
      );
    }
    expect(
      {for (final call in canvas.invocations) call.invocation.memberName},
      {#save, #translate, #drawVertices, #restore},
    );
  });

  for (final MapEntry(key: name, value: shape) in _shapes.entries) {
    test('$name have a soft shadow, a shade inside and a soft line', () async {
      final box = _box(70, 50, Radius.zero);
      Path outline(ShapeBorder shape, Rect rect) =>
          shape.getOuterPath(rect, textDirection: TextDirection.rtl);
      const by = Offset(2, 3);
      for (final sigma in [1.2, 5.0]) {
        final cast = outline(shape, box.outerRect.shift(by));
        final right = _soft(cast.contains, sigma);
        expect(
          _apart(
            await _drawn(
              (canvas) => paintSoftShadow(
                canvas,
                box,
                shape: shape,
                textDirection: TextDirection.rtl,
                color: _black,
                sigma: sigma,
                offset: by,
              ),
            ),
            right,
          ),
          lessThan(8),
        );
        bool within(int i) => box.outerRect
            .deflate(1 / _ratio)
            .contains(Offset(i % _side + 0.5, i ~/ _side + 0.5) / _ratio);
        expect(
          _apart(
            await _drawn(
              (canvas) => paintInnerShadow(
                canvas,
                box,
                shape: shape,
                textDirection: TextDirection.rtl,
                color: _black,
                sigma: sigma,
                offset: by,
              ),
            ),
            Float32List.fromList([for (final share in right) 255 - share]),
            within,
          ),
          lessThan(8),
        );
      }
      final corners = RawCornerBorder.maybeFrom(shape);
      if (corners == null) return;
      const width = 4.0;
      final outer = outline(
        corners.outset(const EdgeInsets.all(width / 2)),
        box.outerRect.inflate(width / 2),
      );
      final inner = outline(
        corners.inset(const EdgeInsets.all(width / 2)),
        box.outerRect.deflate(width / 2),
      );
      expect(
        _apart(
          await _drawn(
            (canvas) => paintSoftBorder(
              canvas,
              box,
              shape: shape,
              textDirection: TextDirection.rtl,
              color: _black,
              width: width,
              sigma: 2,
            ),
          ),
          _soft((at) => outer.contains(at) && !inner.contains(at), 2),
        ),
        lessThan(8),
      );
    });
  }

  test('a faint one is as smooth as a strong one', () async {
    final box = _box(80, 70, const Radius.circular(12));
    // On a middle grey a white of a tenth is some 14 steps in all.
    final faint = await _drawn((canvas) {
      canvas.drawColor(const Color(0xFF7F7F7F), BlendMode.src);
      paintSoftShadow(canvas, box, color: const Color(0x1CFFFFFF), sigma: 8);
    });
    final right = _blurred(box, 8);
    expect(
      _apart(
        faint,
        Float32List.fromList([
          for (final share in right) 128 * (1 - share / 255 * 0x1C / 255),
        ]),
      ),
      lessThan(1),
    );
  });

  test('a shader colours it, as strong as the colour is opaque', () async {
    final box = _box(70, 50, const Radius.circular(12));
    const clear = Color(0x00000000);
    // From nothing at the top of the picture to all at its foot.
    const height = _side / _ratio;
    final shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [clear, _black],
    ).createShader(const Rect.fromLTWH(0, 0, height, height));
    const half = Color(0x80FFFFFF);
    final outer = box.inflate(3), inner = box.deflate(3);
    for (final (paint, all) in <(void Function(Canvas), Float32List)>[
      (
        (canvas) =>
            paintSoftShadow(canvas, box, color: half, sigma: 4, shader: shader),
        _blurred(box, 4),
      ),
      (
        (canvas) => paintSoftShadow(
          canvas,
          box,
          color: half,
          sigma: 4,
          shape: _shapes['a star'],
          shader: shader,
        ),
        _soft(_shapes['a star']!.getOuterPath(box.outerRect).contains, 4),
      ),
      (
        (canvas) => paintSoftBorder(
          canvas,
          box,
          color: half,
          width: 6,
          sigma: 4,
          shader: shader,
        ),
        _soft((at) => outer.contains(at) && !inner.contains(at), 4),
      ),
    ]) {
      expect(
        _apart(
          await _drawn(paint),
          Float32List.fromList([
            for (var i = 0; i < all.length; i++)
              all[i] * (i ~/ _side + 0.5) / _side * 128 / 255,
          ]),
        ),
        lessThan(5),
      );
    }
  });

  test('a shape that is a rounded box is drawn as one', () async {
    final box = _box(70, 40, Radius.zero);
    expect(
      _apart(
        await _drawn(
          (canvas) => paintSoftShadow(
            canvas,
            box,
            shape: const StadiumBorder(),
            color: _black,
            sigma: 3,
            outside: true,
          ),
        ),
        await _drawn(
          (canvas) => paintSoftShadow(
            canvas,
            _box(70, 40, const Radius.circular(20)),
            color: _black,
            sigma: 3,
            outside: true,
          ),
        ),
      ),
      0,
    );
  });

  test('a shape well inside its box: the shade fills the box', () async {
    final box = _box(90, 60, Radius.zero);
    for (final shape in const [
      RoundedRectangleBorder(borderRadius: _round),
      RawCornerBorder(style: RawCornerStyle.bevel, borderRadius: _round),
    ]) {
      final inner = box.outerRect.deflate(8);
      final hole = shape.getOuterPath(inner);
      final right = _soft(hole.contains, 3);
      final shade = await _drawn(
        (canvas) => paintInnerShadow(
          canvas,
          box,
          shape: _Within(shape, 8),
          color: _black,
          sigma: 3,
        ),
      );
      bool within(int i) => box.outerRect
          .deflate(1 / _ratio)
          .contains(Offset(i % _side + 0.5, i ~/ _side + 0.5) / _ratio);
      expect(
        _apart(
          shade,
          Float32List.fromList([for (final v in right) 255 - v]),
          within,
        ),
        lessThan(6),
        reason: '$shape',
      );
      final cast = await _drawn(
        (canvas) => paintSoftShadow(
          canvas,
          box,
          shape: _Within(shape, 8),
          color: _black,
          sigma: 3,
        ),
      );
      expect(_apart(cast, right), lessThan(6), reason: '$shape');
    }
  });

  group('a box decoration', () {
    const plain = BoxDecoration(
      color: Color(0xFFFFFFFF),
      borderRadius: BorderRadiusDirectional.only(topStart: Radius.circular(9)),
      boxShadow: [
        BoxShadow(blurRadius: 7, offset: Offset(2, 3), spreadRadius: 2),
        BoxShadow(blurRadius: 4, blurStyle: BlurStyle.outer),
        BoxShadow(offset: Offset(1, 1)),
      ],
    );
    const soft = RawBoxDecoration(
      color: Color(0xFFFFFFFF),
      borderRadius: BorderRadiusDirectional.only(topStart: Radius.circular(9)),
      boxShadow: [
        BoxShadow(blurRadius: 7, offset: Offset(2, 3), spreadRadius: 2),
        BoxShadow(blurRadius: 4, blurStyle: BlurStyle.outer),
        BoxShadow(offset: Offset(1, 1)),
      ],
    );
    setUp(() => debugDisableShadows = false);
    tearDown(() => debugDisableShadows = true);

    test("looks as Flutter's", () async {
      for (final (theirs, ours) in [
        (plain, soft),
        (
          const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(blurRadius: 7)],
          ),
          const RawBoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(blurRadius: 7)],
          ),
        ),
      ]) {
        final [a, b] = [
          for (final box in <BoxDecoration>[theirs, ours])
            await _drawn(
              (canvas) => box.createBoxPainter().paint(
                canvas,
                const Offset(30, 40),
                const ImageConfiguration(
                  size: Size(60, 40),
                  textDirection: TextDirection.rtl,
                ),
              ),
            ),
        ];
        // The engine's blur is off by itself.
        expect(_apart(a, b), lessThan(10));
      }
    });

    test('blurs nothing', () {
      final canvas = TestRecordingCanvas();
      const RawBoxDecoration(boxShadow: [BoxShadow(blurRadius: 7)])
          .createBoxPainter()
          .paint(
            canvas,
            Offset.zero,
            const ImageConfiguration(size: Size(60, 40)),
          );
      expect(
        [for (final call in canvas.invocations) call.invocation.memberName],
        [#save, #translate, #drawVertices, #restore],
      );
    });

    // A row that comes in starts with no height, and its shadow may be smaller.
    test('casts nothing where a spread leaves nothing of it', () {
      List<Symbol> drawn(double spread, Size size) {
        final shadows = [BoxShadow(blurRadius: 7, spreadRadius: spread)];
        final radius = BorderRadius.circular(9);
        final canvas = TestRecordingCanvas();
        for (final decoration in <Decoration>[
          RawBoxDecoration(borderRadius: radius, boxShadow: shadows),
          RawBoxDecoration(shape: BoxShape.circle, boxShadow: shadows),
          for (final shape in _shapes.values)
            RawShapeDecoration(shape: shape, shadows: shadows),
        ]) {
          decoration
              .createBoxPainter(() {})
              .paint(
                canvas,
                Offset.zero,
                ImageConfiguration(
                  size: size,
                  textDirection: TextDirection.ltr,
                ),
              );
        }
        paintSoftShadow(
          canvas,
          radius.toRRect(Offset.zero & size),
          color: _black,
          sigma: 3,
          spread: spread,
        );
        return [
          for (final call in canvas.invocations) call.invocation.memberName,
        ];
      }

      for (final size in const [
        Size(60, 0),
        Size(60, 6),
        Size(0, 40),
        Size.zero,
      ]) {
        expect(
          drawn(-4, size),
          isNot(contains(#drawVertices)),
          reason: '$size',
        );
      }
      // Grown, even a line has one.
      expect(drawn(4, const Size(60, 0)), contains(#drawVertices));
    });

    test('stays one on its way to another', () {
      expect(BoxDecoration.lerp(plain, plain, 0.5), isA<BoxDecoration>());
      expect(Decoration.lerp(plain, soft, 0.5), isA<RawBoxDecoration>());
      expect(Decoration.lerp(soft, soft, 0.5), soft);
      expect(soft.copyWith(color: _black), isA<RawBoxDecoration>());
      expect(soft.copyWith(color: _black).color, _black);
      expect(soft.copyWith(color: _black).boxShadow, soft.boxShadow);
      expect(soft.scale(0.5).boxShadow!.first.blurRadius, 3.5);
    });
  });

  test('a shadow of a style is drawn as the engine draws it', () async {
    final hidden = debugDisableShadows;
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = hidden);
    final cast = RRect.fromRectXY(const Rect.fromLTWH(30, 30, 60, 48), 12, 12);
    for (final shadow in const [
      BoxShadow(blurRadius: 9, offset: Offset(2, 3)),
      BoxShadow(color: Color(0x80000000), offset: Offset(0, 4)),
      BoxShadow(blurRadius: 6, blurStyle: BlurStyle.outer),
    ]) {
      final a = await _drawn(
        (canvas) =>
            canvas.drawRRect(cast.shift(shadow.offset), shadow.toPaint()),
      );
      final b = await _drawn((canvas) => paintBoxShadow(canvas, cast, shadow));
      expect(_apart(a, b), lessThan(10), reason: '$shadow');
    }
  });

  group('a shape decoration', () {
    const shadows = [
      BoxShadow(blurRadius: 9, offset: Offset(2, 3), spreadRadius: 2),
      BoxShadow(color: Color(0x80000000), offset: Offset(0, 4)),
    ];
    for (final MapEntry(key: name, value: shape) in _shapes.entries) {
      test("looks as Flutter's, $name", () async {
        Future<Float32List> of(Decoration decoration) => _drawn((canvas) {
          final painter = decoration.createBoxPainter(() {});
          painter.paint(
            canvas,
            const Offset(30, 30),
            const ImageConfiguration(
              size: Size(60, 48),
              textDirection: TextDirection.ltr,
            ),
          );
          painter.dispose();
        });
        final hidden = debugDisableShadows;
        debugDisableShadows = false;
        final a = await of(
          ShapeDecoration(
            color: const Color(0xFF808080),
            shape: shape,
            shadows: shadows,
          ),
        );
        final b = await of(
          RawShapeDecoration(
            color: const Color(0xFF808080),
            shape: shape,
            shadows: shadows,
          ),
        );
        debugDisableShadows = hidden;
        expect(_apart(a, b), lessThan(12));
      });
    }

    test('stays one on its way to another', () {
      const soft = RawShapeDecoration(
        color: _black,
        shape: CircleBorder(),
        shadows: shadows,
      );
      const plain = ShapeDecoration(color: _black, shape: StadiumBorder());
      expect(Decoration.lerp(plain, soft, 0.5), isA<RawShapeDecoration>());
      expect(Decoration.lerp(soft, plain, 0.5), isA<ShapeDecoration>());
      expect(
        Decoration.lerp(const BoxDecoration(), soft, 0.5),
        isA<RawShapeDecoration>(),
      );
      expect(Decoration.lerp(null, soft, 0.5), isA<RawShapeDecoration>());
      expect(Decoration.lerp(soft, soft, 0.5), soft);
    });
  });

  group('a net that is worked out', () {
    List<Object?> nets(void Function(Canvas canvas) paint) {
      final canvas = TestRecordingCanvas();
      paint(canvas);
      return [
        for (final call in canvas.invocations)
          if (call.invocation.memberName == #drawVertices)
            call.invocation.positionalArguments.first,
      ];
    }

    final box = _box(50, 30, const Radius.circular(8));

    test('is drawn again wherever the page has scrolled to', () {
      for (final paint in <void Function(Canvas canvas, RRect box)>[
        (canvas, box) => paintSoftShadow(canvas, box, color: _black, sigma: 3),
        (canvas, box) => paintSoftShadow(
          canvas,
          box,
          color: _black,
          sigma: 3,
          outside: true,
        ),
        (canvas, box) => paintInnerShadow(canvas, box, color: _black, sigma: 3),
        (canvas, box) =>
            paintSoftBorder(canvas, box, color: _black, width: 2, sigma: 3),
        for (final shape in _shapes.values)
          (canvas, box) => paintSoftShadow(
            canvas,
            box,
            shape: shape,
            textDirection: TextDirection.ltr,
            color: _black,
            sigma: 3,
          ),
      ]) {
        final all = nets((canvas) {
          paint(canvas, box);
          for (var y = 0.0; y < 300; y += 7.3) {
            paint(canvas, box.shift(Offset(0.1, -y)));
          }
        });
        expect(all, hasLength(43));
        expect(all.toSet(), hasLength(1));
      }
    });

    test('is another one for another size, softness or colour', () {
      final all = nets((canvas) {
        void draw(RRect box, double sigma, Color color) =>
            paintSoftShadow(canvas, box, color: color, sigma: sigma);
        for (var i = 0; i < 2; i++) {
          draw(box, 3, _black);
          draw(box, 4, _black);
          draw(box, 3, const Color(0xFF4060FF));
          draw(box.inflate(1), 3, _black);
        }
      });
      expect(all.toSet(), hasLength(4));
      expect(all.sublist(0, 4), all.sublist(4));
    });

    test('is let go when many others came since, and made anew', () async {
      void draw(Canvas canvas, double wider) => paintSoftShadow(
        canvas,
        _box(50 + wider, 30, const Radius.circular(8)),
        color: _black,
        sigma: 3,
      );
      final before = await _drawn((canvas) => draw(canvas, 0));
      final first = nets((canvas) => draw(canvas, 0)).single;
      nets((canvas) {
        for (var i = 1; i <= 600; i++) {
          draw(canvas, i / 8);
        }
      });
      expect(nets((canvas) => draw(canvas, 0)).single, isNot(same(first)));
      expect(_apart(before, await _drawn((canvas) => draw(canvas, 0))), 0);
    });

    test("has a shader's colours where the shader lies", () async {
      final shader = ui.Gradient.linear(
        const Offset(20, 0),
        const Offset(100, 0),
        [_black, const Color(0x00000000)],
      );
      Future<Float32List> at(Offset by) => _drawn((canvas) {
        final here = box.shift(-box.outerRect.topLeft + by);
        paintSoftShadow(canvas, here, color: _black, sigma: 3, shader: shader);
      });
      final left = await at(const Offset(20, 45));
      final right = await at(const Offset(60, 45));
      double most(Float32List all) => all.reduce(math.max);
      expect(most(left), greaterThan(200));
      expect(most(right), inInclusiveRange(80, 130));
    });
  });

  test('what has no softness, no size or no colour', () {
    final canvas = TestRecordingCanvas();
    final box = _box(50, 30, const Radius.circular(8));
    paintSoftShadow(canvas, RRect.zero, color: _black, sigma: 3);
    paintInnerShadow(canvas, RRect.zero, color: _black, sigma: 3);
    paintSoftShadow(canvas, box, color: const Color(0x00000000), sigma: 3);
    paintInnerShadow(canvas, box, color: const Color(0x00000000), sigma: 3);
    paintSoftBorder(canvas, RRect.zero, color: _black, width: 2, sigma: 3);
    paintSoftBorder(canvas, box, color: _black, width: 0, sigma: 3);
    expect(canvas.invocations, isEmpty);
    paintSoftShadow(canvas, box, color: _black, sigma: 0);
    paintInnerShadow(canvas, box, color: _black, sigma: 0);
    // All of a box is in the shade when nothing of it is left.
    paintInnerShadow(canvas, box, color: _black, sigma: 3, spread: 20);
    expect(
      [for (final call in canvas.invocations) call.invocation.memberName],
      [#drawRRect, #drawPath, #drawRect],
    );
  });
}
