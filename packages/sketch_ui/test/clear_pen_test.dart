// A see-through pen draws its ink straight on the page. It used a layer for each stroke,
// which a phone's browser draws in passes of its own, again in every frame: 34 of them
// on a page of cards. The strokes look as they did in one.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

const _size = Size(140, 90);
const _ground = Color(0xFFF7F3E8);

// Two crossing strokes and a round one, as a card and a radio button have.
Path _strokes() => Path()
  ..moveTo(8, 12)
  ..quadraticBezierTo(60, 9, 128, 13)
  ..moveTo(12, 6)
  ..quadraticBezierTo(9, 40, 13, 80)
  ..addOval(const Rect.fromLTWH(40, 26, 44, 44));

Paint _ink(double width, double strength) => Paint()
  ..color = const Color(0xFF24303F).withValues(alpha: strength)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Future<ByteData> _picture(void Function(Canvas canvas) draw) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(3)
    ..drawRect(Offset.zero & _size, Paint()..color = _ground);
  draw(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (_size.width * 3).round(),
    (_size.height * 3).round(),
  );
  picture.dispose();
  final bytes = (await image.toByteData())!;
  image.dispose();
  return bytes;
}

void main() {
  for (final (name, pen) in const [
    ('marker', SketchPen.marker),
    ('chalk', SketchPen.chalk),
    ('ballpoint', SketchPen.ballpoint),
    ('charcoal', SketchPen.charcoal),
  ]) {
    test('the $name lays nothing in a layer', () {
      final canvas = TestRecordingCanvas();
      pen.draw(canvas, _strokes(), _ink(1.5, 1), seed: 7);
      final calls = canvas.invocations.map(
        (call) => call.invocation.memberName,
      );
      expect(calls, contains(#drawPath));
      expect(calls, isNot(contains(#saveLayer)));
    });

    for (final (width, strength) in const [
      (1.5, 1.0),
      (1.2, 0.8),
      (1.0, 1.0),
    ]) {
      testWidgets('its strokes look the same, $name $width $strength', (
        tester,
      ) async {
        await tester.runAsync(() async {
          final before = await _picture((canvas) {
            canvas.saveLayer(
              null,
              Paint()
                ..color = const Color(0xFF000000)
                    .withValues(alpha: pen.opacity),
            );
            pen
                .copyWith(opacity: 1)
                .draw(canvas, _strokes(), _ink(width, strength), seed: 7);
            canvas.restore();
          });
          final after = await _picture(
            (canvas) =>
                pen.draw(canvas, _strokes(), _ink(width, strength), seed: 7),
          );
          var most = 0, inkBefore = 0, inkAfter = 0;
          for (var i = 0; i < before.lengthInBytes; i += 4) {
            final a = before.getUint8(i), b = after.getUint8(i);
            most = math.max(most, (a - b).abs());
            inkBefore += 0xF7 - a;
            inkAfter += 0xF7 - b;
          }
          // The ballpoint went over its middle four times, each time a little wider, which
          // darkened the outermost pixel of the line in this renderer: a pixel of the
          // screen's, at most a third as dark as the ink.
          expect(most, lessThan(80));
          expect(inkAfter / inkBefore, closeTo(1, 0.055));
        });
      });
    }
  }
}
