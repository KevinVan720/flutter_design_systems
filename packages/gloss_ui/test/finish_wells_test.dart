import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A well is pressed into the porcelain: it takes the finish the page has, at
/// its own tone.
void main() {
  const finish = Color(0xFFE1CDB8);

  for (final brightness in Brightness.values) {
    test('a finish colours the wells too, in ${brightness.name} mode', () {
      final own = GlossThemeData.jade(brightness).colors;
      final c = GlossThemeData.from(
        gel: const Color(0xFF783F74),
        finish: finish,
        brightness: brightness,
      ).colors;
      final page = RawHct.fromColor(c.page), well = RawHct.fromColor(c.well);
      expect((well.hue - page.hue).abs(), lessThan(12));
      // As light or dark as it was, so what stands on it reads as before.
      expect(well.tone, closeTo(RawHct.fromColor(own.well).tone, .6));
    });

    test('without a finish they stay as they are, in ${brightness.name}', () {
      final c = GlossThemeData.from(
        gel: const Color(0xFF783F74),
        brightness: brightness,
      ).colors;
      expect(c.well, GlossThemeData.jade(brightness).colors.well);
    });
  }
}
