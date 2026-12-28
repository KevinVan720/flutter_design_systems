// The shade at the edge of a well is the well's own soft shape over a darker one. A
// ring that is blurred a browser without WebAssembly draws again for every frame.
import 'dart:ui' as ui;

import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const colors = ApplianceColors.light;
  const rect = Rect.fromLTWH(10, 10, 120, 80);
  const face = Color(0xFFD9DCC9);
  const well = ApplianceSurfaceDecoration(top: face, bottom: face, lift: -1);

  test('no ring is blurred', () {
    final canvas = TestRecordingCanvas();
    paintApplianceSurface(canvas, rect, well, colors);
    final rings = [
      for (final call in canvas.invocations)
        if (call.invocation.memberName == #drawDRRect)
          call.invocation.positionalArguments.last as Paint,
    ];
    expect(rings, isNotEmpty);
    expect(rings.where((paint) => paint.maskFilter != null), isEmpty);
  });

  testWidgets('it is darkest along the top and gone at the middle', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      paintApplianceSurface(Canvas(recorder), rect, well, colors);
      final picture = recorder.endRecording();
      final image = await picture.toImage(140, 100);
      final bytes = (await image.toByteData())!;
      int at(int y) => bytes.getUint8((y * 140 + 70) * 4);
      image.dispose();
      picture.dispose();
      final plain = (face.r * 255).round();
      // Row 10 is the rim. What the ring left under it: 22 % of the shade, less
      // and less of it.
      expect(at(11), lessThan(plain - 3));
      expect(at(12), greaterThan(at(11)));
      expect(at(13), greaterThanOrEqualTo(at(12)));
      expect(at(50), plain);
    });
  });
}
