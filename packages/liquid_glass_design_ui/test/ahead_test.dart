import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/ahead.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/warm_up.dart';

void main() {
  const box = ui.Rect.fromLTWH(0, 0, 9, 9);
  ui.Paint soft() =>
      ui.Paint()..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3);

  test('a blurred shape is seen, in a layer and a cut as well', () {
    expect(Ahead.isSoft((c) => c.drawRect(box, ui.Paint())), isFalse);
    expect(Ahead.isSoft((c) => c.drawRect(box, soft())), isTrue);
    expect(
      Ahead.isSoft(
        (c) => c
          ..save()
          ..clipRect(box)
          ..saveLayer(box, ui.Paint())
          ..drawCircle(box.center, 3, soft())
          ..restore()
          ..restore(),
      ),
      isTrue,
    );
    expect(
      Ahead.isSoft(
        (c) => c.drawShadow(ui.Path(), const ui.Color(0xFF000000), 2, false),
      ),
      isTrue,
    );
  });

  testWidgets('all that the warm-up of a browser draws can be looked at', (
    t,
  ) async {
    WarmUp.web = true;
    addTearDown(() => WarmUp.web = false);
    // Some are drawn with the package's own shaders.
    await t.runAsync(GlassPrograms.load);
    final rec = ui.PictureRecorder();
    ui.Canvas(rec).drawPaint(ui.Paint());
    final image = rec.endRecording().toImageSync(64, 64);
    final all = [
      for (final one in WarmUp.drawings(image)) Ahead.isSoft(one.draw),
    ];
    expect(all, contains(true));
    expect(all.where((soft) => soft).length, lessThan(all.length / 4));
  });
}
