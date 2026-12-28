// What the pencil lays as triangles on the web looks like the path it is laid
// from.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

const _size = Size(240, 120);

void main() {
  setUp(() => SketchPencil.lays = true);
  tearDown(() => SketchPencil.lays = false);

  final box = Path(), loop = Path(), row = Path();
  final boxLine = SketchPencil.box(
    7,
    (Offset.zero & _size).deflate(12),
    wobble: 1.6,
    overshoot: 3,
    fill: box,
  );
  final loopLine = SketchPencil.loop(
    7,
    RRect.fromRectAndRadius(
      (Offset.zero & _size).deflate(12),
      const Radius.circular(20),
    ),
    wobble: 1.4,
    fill: loop,
  );
  // A row under a pointer: low and wide, with no line over its corners.
  SketchPencil.box(
    9,
    const Rect.fromLTWH(6, 40, 228, 26),
    wobble: 1.2,
    overshoot: 0,
    fill: row,
  );
  final hatch = SketchPencil.hatch(7, (Offset.zero & _size).deflate(30));
  final pen = Paint()
    ..color = const Color(0xFF202124)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4
    ..strokeCap = StrokeCap.round;
  const wash = Color(0x552453C0);

  for (final (name, laid, path) in <(String, _Draw, _Draw)>[
    (
      'the line of a box',
      (canvas) => SketchPencil.ink(canvas, boxLine, pen),
      (canvas) => canvas.drawPath(boxLine, pen),
    ),
    (
      'the line of a round box',
      (canvas) => SketchPencil.ink(canvas, loopLine, pen),
      (canvas) => canvas.drawPath(loopLine, pen),
    ),
    (
      'hatching',
      (canvas) => SketchPencil.ink(canvas, hatch, pen, crosses: false),
      (canvas) => canvas.drawPath(hatch, pen),
    ),
    (
      'the paper of a box',
      (canvas) => SketchPencil.paper(canvas, box, wash),
      (canvas) => canvas.drawPath(box, Paint()..color = wash),
    ),
    (
      'the wash of a row',
      (canvas) => SketchPencil.paper(canvas, row, wash),
      (canvas) => canvas.drawPath(row, Paint()..color = wash),
    ),
    (
      'the paper of a round box',
      (canvas) => SketchPencil.paper(canvas, loop, wash),
      (canvas) => canvas.drawPath(loop, Paint()..color = wash),
    ),
  ]) {
    for (final ratio in [1.0, 2.0]) {
      testWidgets('$name, at $ratio', (tester) async {
        tester.view.devicePixelRatio = ratio;
        addTearDown(tester.view.reset);
        final (a, b) = (await tester.runAsync(
          () async => (await _drawn(laid, ratio), await _drawn(path, ratio)),
        ))!;
        var most = 0, sum = 0;
        for (var i = 0; i < a.length; i++) {
          final off = (a[i] - b[i]).abs();
          if (off > most) most = off;
          sum += off;
        }
        // An edge may fall a third of a pixel to one side.
        expect(most, lessThan(name == 'the wash of a row' ? 45 : 105));
        expect(sum / a.length, lessThan(4));
      });
    }
  }

  testWidgets('off the web it draws paths', (tester) async {
    SketchPencil.lays = false;
    void draw(Canvas canvas) {
      SketchPencil.paper(canvas, box, wash);
      SketchPencil.ink(canvas, boxLine, pen);
    }

    expect(draw, paintsExactlyCountTimes(#drawPath, 2));
    expect(draw, paintsExactlyCountTimes(#drawVertices, 0));
  });
}

typedef _Draw = void Function(Canvas canvas);

Future<Uint8List> _drawn(_Draw draw, double ratio) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(ratio)
    ..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  draw(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (_size.width * ratio).round(),
    (_size.height * ratio).round(),
  );
  picture.dispose();
  final bytes = await image.toByteData();
  image.dispose();
  return bytes!.buffer.asUint8List();
}
