// The value of a dial stands clear of the nib that points to it.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

const _words = Color(0xFFFF00FF), _nib = Color(0xFF00FF00);

void main() {
  setUpAll(pixelLoadFonts);

  for (final label in ['21 °C', '26.5 °C']) {
    testWidgets('no value of a dial has its nib at the words, $label', (
      tester,
    ) async {
      setView(tester, 2);
      final picture = GlobalKey();
      for (var value = 10.0; value <= 30; value += 0.5) {
        await tester.pumpWidget(
          host(
            RepaintBoundary(
              key: picture,
              child: PixelDialPicker(
                value: value,
                min: 10,
                max: 30,
                step: 0.5,
                semanticLabel: 'Warmth',
                format: (_, _) => label,
                style: const PixelStyle(
                  foregroundColor: WidgetStatePropertyAll(_words),
                  overlayColor: WidgetStatePropertyAll(_nib),
                ),
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        final whole = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(picture),
        );
        final unit = PixelGrid.of(tester.element(find.byType(PixelDialPicker)))
            .unit;
        final (:words, :nib) = (await tester.runAsync(() async {
          // A pixel of the picture is one of the art.
          final image = await whole.toImage(pixelRatio: 1 / unit);
          final data = (await image.toByteData())!;
          final words = <Offset>[], nib = <Offset>[];
          final middle = image.width / 2;
          for (var y = 0; y < image.height; y++) {
            for (var x = 0; x < image.width; x++) {
              final at = data.getUint32((y * image.width + x) * 4);
              final here = Offset(x.toDouble(), y.toDouble());
              if (at == 0xFF00FFFF) words.add(here);
              // The track is of the same colour, farther out.
              if (at == 0x00FF00FF &&
                  (here - Offset(middle, middle)).distance < middle * 0.86) {
                nib.add(here);
              }
            }
          }
          image.dispose();
          return (words: words, nib: nib);
        }))!;
        expect(words, isNotEmpty);
        expect(nib, isNotEmpty);
        for (final one in words) {
          for (final other in nib) {
            final apart = one - other;
            expect(
              apart.dx.abs() > 1 || apart.dy.abs() > 1,
              isTrue,
              reason: 'At $value the nib touches the words at $one.',
            );
          }
        }
      }
    });
  }
}
