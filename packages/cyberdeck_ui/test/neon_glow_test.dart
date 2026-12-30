// The glow of a neon line is drawn without a blur, which a phone's browser works out in
// passes of its own, again in every frame: 30 lines on a page of cards. It looks as a
// blurred line does.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = Size(150, 70);
const _color = Color(0xFF00E5FF);

CyberdeckCutBorder _border(RawCornerStyle style, double width) =>
    CyberdeckCutBorder(
      side: BorderSide(color: _color, width: width),
      style: style,
      borderRadius: BorderRadius.circular(10),
      line: CyberdeckLineStyle.glow,
    );

Future<ByteData> _picture(void Function(Canvas canvas, Rect rect) draw) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(3)
    ..drawColor(const Color(0xFF05080C), BlendMode.src);
  draw(canvas, (Offset.zero & _size).deflate(15));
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
  for (final style in RawCornerStyle.values) {
    for (final width in [1.0, 2.0]) {
      final border = _border(style, width);
      test('it blurs nothing, ${style.name} $width', () {
        final canvas = TestRecordingCanvas();
        border.paint(canvas, Offset.zero & _size);
        final calls = [for (final call in canvas.invocations) call.invocation];
        expect(calls.map((call) => call.memberName), contains(#drawVertices));
        expect(
          calls
              .expand((call) => call.positionalArguments)
              .whereType<Paint>()
              .where((paint) => paint.maskFilter != null),
          isEmpty,
        );
      });

      testWidgets('it looks like a blurred line, ${style.name} $width', (
        tester,
      ) async {
        await tester.runAsync(() async {
          final now = await _picture(border.paint);
          final blurred = await _picture((canvas, rect) {
            final in_ = width / 2;
            canvas.drawPath(
              border.inset(EdgeInsets.all(in_)).getOuterPath(rect.deflate(in_)),
              Paint()
                ..color = _color.withValues(
                  alpha: math.min(1, 0.6 * border.glow),
                )
                ..style = PaintingStyle.stroke
                ..strokeWidth = width * (0.5 + border.glow)
                ..maskFilter = MaskFilter.blur(
                  BlurStyle.normal,
                  border.glowSigma * border.glow,
                ),
            );
            border.withLine(CyberdeckLineStyle.solid).paint(canvas, rect);
          });
          var most = 0;
          for (var i = 0; i < now.lengthInBytes; i++) {
            most = math.max(
              most,
              (now.getUint8(i) - blurred.getUint8(i)).abs(),
            );
          }
          // Round a concave corner the line's two edges are those of a border: they
          // come together a little at the middle of the bite.
          final near = style == RawCornerStyle.concave ? 48 : 12;
          expect(most, lessThan(near));
        });
      });
    }
  }
}
