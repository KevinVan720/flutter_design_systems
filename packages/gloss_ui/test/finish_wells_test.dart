import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_parts.dart';

/// Wells, cards and panels are of the porcelain: they take the finish the page
/// has, each at its own tone. What is lit by the gel takes the gel's hue.
void main() {
  const finish = Color(0xFFE1CDB8), gel = Color(0xFF783F74);
  double tone(Color color) => RawHct.fromColor(color).tone;

  for (final brightness in Brightness.values) {
    final own = GlossThemeData.jade(brightness).colors;

    test(
      'a finish colours wells, cards and panels, in ${brightness.name} mode',
      () {
        final c = GlossThemeData.from(
          gel: gel,
          finish: finish,
          brightness: brightness,
        ).colors;
        final hue = RawHct.fromColor(c.page).hue;
        for (final (part, now, before) in [
          ('a well', c.well, own.well),
          (
            'a card',
            GlossSurfaceDecoration.porcelain(c).middle,
            GlossSurfaceDecoration.porcelain(own).middle,
          ),
          (
            'a menu',
            glossPanelDecoration(c).bottom,
            glossPanelDecoration(own).bottom,
          ),
        ]) {
          expect(
            (RawHct.fromColor(now).hue - hue).abs(),
            lessThan(25),
            reason: part,
          );
          // As light or dark as it was, so what stands on it reads as before.
          expect(tone(now), closeTo(tone(before), .6), reason: part);
        }
      },
    );

    test('a chosen row is lit in the gel, in ${brightness.name} mode', () {
      final c = GlossThemeData.from(gel: gel, brightness: brightness).colors;
      final lit = glossLitFloor(c).middle;
      expect(
        (RawHct.fromColor(lit).hue - RawHct.fromColor(gel).hue).abs(),
        lessThan(25),
      );
      expect(tone(lit), closeTo(tone(glossLitFloor(own).middle), .6));
    });

    test('without a finish they stay as they are, in ${brightness.name}', () {
      final c = GlossThemeData.from(gel: gel, brightness: brightness).colors;
      expect(c.well, own.well);
      expect(
        GlossSurfaceDecoration.porcelain(c).middle,
        GlossSurfaceDecoration.porcelain(own).middle,
      );
      expect(glossPanelDecoration(c).top, glossPanelDecoration(own).top);
    });
  }
}
