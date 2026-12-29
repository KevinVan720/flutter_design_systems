// The words on a filled button under each screen the package ships: the glow
// is the screen's own light spread over it, and on a bright fill it falls on
// the dark letters too.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'faces.dart';
import 'palettes.dart';
import 'support/painted.dart';

// Read at a phone's three pixels to a point. A stroke is thinner on Linux than
// on a Mac, so more of the fill's light falls on it: 5.0 and 4.8 to 1 against
// 5.8 and 5.3. At one pixel to a point it is 3.9 on Linux, 5.5 and 5.1 on a Mac.
const _ratio = 3.0;

void main() {
  setUpAll(loadFaces);

  for (final (name, id, crt) in [
    ('subtle', 'standard', TermCrt.subtle),
    ('phosphor', 'phosphor', TermCrt.phosphor),
    ('amber', 'amber', TermCrt.amber),
  ]) {
    testWidgets('the words on a filled button read under TermCrt.$name', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(400, 200) * _ratio
        ..devicePixelRatio = _ratio;
      addTearDown(tester.view.reset);
      const frame = ValueKey('frame');
      final theme = termPreset(id, Brightness.dark);
      await tester.pumpWidget(
        TermApp(
          theme: theme,
          darkTheme: theme,
          brightness: Brightness.dark,
          home: Center(
            child: RepaintBoundary(
              key: frame,
              child: TermCrtScreen(
                // The lines across the screen darken both alike.
                crt: crt.copyWith(scanlines: 0),
                child: ColoredBox(
                  color: theme.background,
                  child: SizedBox(
                    width: 300,
                    height: 100,
                    child: Center(
                      child: TermButton.filled(
                        label: const Text('Send now'),
                        onPressed: () {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final pixels = await paintedPixels(
        tester,
        find.byKey(frame),
        pixelRatio: _ratio,
      );
      final wide = (300 * _ratio).round();
      final corner = tester.getTopLeft(find.byKey(frame));
      final label = tester.getRect(find.text('Send now'));
      final words = Rect.fromPoints(
        (label.topLeft - corner) * _ratio,
        (label.bottomRight - corner) * _ratio,
      );
      // The darkest and the brightest pixel under the words: a letter's
      // stroke and the fill.
      var dark = const Color(0xFFFFFFFF), light = const Color(0xFF000000);
      for (var y = words.top.ceil(); y < words.bottom; y++) {
        for (var x = words.left.ceil(); x < words.right; x++) {
          final i = (y * wide + x) * 4;
          final at = Color.fromARGB(
            255,
            pixels[i],
            pixels[i + 1],
            pixels[i + 2],
          );
          final bright = at.computeLuminance();
          if (bright < dark.computeLuminance()) dark = at;
          if (bright > light.computeLuminance()) light = at;
        }
      }
      expect(RawPalette.contrastRatio(dark, light), greaterThanOrEqualTo(4.5));
    });
  }
}
