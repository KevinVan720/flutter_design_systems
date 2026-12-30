import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/ramp.dart';

const _size = Size(180, 90);

Future<Uint8List> _drawn(ui.Shader shader) async {
  final rec = ui.PictureRecorder();
  ui.Canvas(rec).drawRect(Offset.zero & _size, ui.Paint()..shader = shader);
  final picture = rec.endRecording(),
      image = await picture.toImage(_size.width.toInt(), _size.height.toInt());
  picture.dispose();
  final data = await image.toByteData();
  image.dispose();
  return data!.buffer.asUint8List();
}

int _apart(Uint8List a, Uint8List b) {
  var most = 0;
  for (var i = 0; i < a.length; i++) {
    most = math.max(most, (a[i] - b[i]).abs());
  }
  return most;
}

void main() {
  final own = Ramp.own;
  setUp(() => Ramp.own = true);
  tearDown(() => Ramp.own = own);

  // What the parts have: a veil, a light, a switch's track, a chart's fill, and more colours than it takes.
  final some = <String, (List<Color>, List<double>?)>{
    'two colours': (const [Color(0xFF102040), Color(0xFFE0D0B0)], null),
    'one that gets clear': (const [Color(0xFF000000), Color(0x00000000)], null),
    'three at places of their own': (
      const [Color(0xE6FFFFFF), Color(0xDEFFFFFF), Color(0x20208040)],
      const [0, .6, 1],
    ),
    'some that begin and end within': (
      const [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0x00FF8000)],
      const [.2, .5, .8],
    ),
    'a step': (
      const [
        Color(0xFF2060C0),
        Color(0xFF2060C0),
        Color(0xFFC06020),
        Color(0xFFC06020),
      ],
      const [0, .5, .5, 1],
    ),
    'thirteen': (
      [for (var i = 0; i <= 12; i++) Color.fromRGBO(255, 255, 255, i / 12)],
      null,
    ),
    'sixteen': (
      [for (var i = 0; i < 16; i++) Color.fromRGBO(i * 17, 40, 90, 1)],
      null,
    ),
  };

  for (final MapEntry(key: name, value: (colors, stops)) in some.entries) {
    testWidgets('ramp: $name look as Flutter\'s, along a line and round', (
      t,
    ) async {
      await t.runAsync(() async {
        await Ramp.load();
        expect(Ramp.ready, isTrue);
        const from = Offset(10, 20), to = Offset(160, 70);
        final all =
            stops ??
            [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
        // A step has its two sides on either side of a line that may lie half a pixel off: it isn't looked at there.
        final step = name == 'a step';
        for (final (mine, flutters) in [
          (
            Ramp.linear(from, to, colors, stops),
            ui.Gradient.linear(from, to, colors, all),
          ),
          (
            Ramp.radial(const Offset(80, 40), 70, colors, stops),
            ui.Gradient.radial(const Offset(80, 40), 70, colors, all),
          ),
        ]) {
          final a = await _drawn(mine), b = await _drawn(flutters);
          if (step) {
            var off = 0;
            for (var i = 0; i < a.length; i++) {
              if ((a[i] - b[i]).abs() > 2) off++;
            }
            expect(off / a.length, lessThan(.02));
          } else {
            expect(_apart(a, b), lessThanOrEqualTo(2));
          }
        }
      });
    });
  }

  testWidgets('ramp: more colours than it takes are drawn by Flutter', (
    t,
  ) async {
    await t.runAsync(Ramp.load);
    final many = [for (var i = 0; i < 17; i++) Color(0xFF000000 + i)];
    expect(Ramp.linear(Offset.zero, const Offset(9, 0), many), _flutters);
    expect(Ramp.radial(Offset.zero, 9, many), _flutters);
    expect(
      Ramp.linear(Offset.zero, const Offset(9, 0), many.take(16).toList()),
      isNot(_flutters),
    );
  });

  testWidgets('ramp: apps for phones and desktops have Flutter\'s own', (
    t,
  ) async {
    await t.runAsync(Ramp.load);
    Ramp.own = own;
    expect((Ramp.own, Ramp.ready), (false, false));
    const two = [Color(0xFF000000), Color(0xFFFFFFFF)];
    expect(Ramp.linear(Offset.zero, const Offset(9, 0), two), _flutters);
    expect(
      const RampGradient(colors: two).createShader(Offset.zero & _size),
      _flutters,
    );
  });

  testWidgets('ramp: a gradient stays one as it changes', (t) async {
    await t.runAsync(Ramp.load);
    const a = RampGradient(colors: [Color(0xFF000000), Color(0xFFFFFFFF)]),
        b = RampGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFFFF0000), Color(0x00FF0000)],
        );
    for (final it in [
      Gradient.lerp(a, b, .5),
      Gradient.lerp(null, a, .5),
      a.scale(.5),
      a.withOpacity(.5),
    ]) {
      expect(it, isA<RampGradient>());
      expect(
        it!.createShader(Offset.zero & _size, textDirection: TextDirection.rtl),
        isNot(_flutters),
      );
    }
  });
}

final _flutters = isA<ui.Gradient>();
