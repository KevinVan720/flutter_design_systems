// What is written on the glass of a readout window reads there, whatever the display: an LCD's glass is pale in dark mode
// too, a fluorescent one's is dark in light mode too.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  const displays = {
    'the usual glass': StudioDisplayTech.glass,
    'an LCD': StudioDisplayTech.lcd,
    'a fluorescent display': StudioDisplayTech.vfd,
    'LED segments': StudioDisplayTech.ledSegment,
    'an OLED': StudioDisplayTech.oled,
  };
  for (final MapEntry(key: name, value: display) in displays.entries) {
    for (final colors in const [StudioColors.light(), StudioColors.dark()]) {
      final theme = StudioThemeData(colors: colors).copyWith(display: display);
      final glass = [theme.colors.readout, theme.colors.readoutLow];
      double worst(Color ink) => glass
          .map((g) => RawPalette.contrastRatio(ink, g))
          .reduce((a, b) => a < b ? a : b);

      for (final tone in [StudioTagTone.lit, StudioTagTone.danger]) {
        testWidgets('a ${tone.name} tag on $name, ${colors.brightness.name}', (
          tester,
        ) async {
          await tester.pumpWidget(
            StudioApp(
              theme: theme,
              home: Center(child: StudioTag(const Text('12'), tone: tone)),
            ),
          );
          final words = tester.widget<RichText>(find.byType(RichText).first);
          expect(worst(words.text.style!.color!), greaterThanOrEqualTo(4.5));
        });
      }

      test('a third trace on $name, ${colors.brightness.name}', () {
        expect(worst(theme.colors.readoutDim), greaterThanOrEqualTo(3));
      });

      test('supporting words on $name, ${colors.brightness.name}', () {
        expect(worst(theme.colors.onReadout), greaterThanOrEqualTo(4.5));
        expect(worst(theme.colors.onReadoutMuted), greaterThanOrEqualTo(4.5));
      });
    }

    // A dark display is as dark in light mode, and what is lit on it has the
    // same colours. Studio's usual glass has a light of its own in each mode.
    if (display == StudioDisplayTech.glass ||
        display == StudioDisplayTech.lcd) {
      continue;
    }
    for (final tone in [StudioTagTone.lit, StudioTagTone.danger]) {
      testWidgets('a ${tone.name} tag on $name is one colour in both modes', (
        tester,
      ) async {
        final inks = <Color>[];
        for (final colors in const [
          StudioColors.light(),
          StudioColors.dark(),
        ]) {
          await tester.pumpWidget(
            StudioApp(
              key: UniqueKey(),
              theme: StudioThemeData(colors: colors).copyWith(display: display),
              home: Center(child: StudioTag(const Text('12'), tone: tone)),
            ),
          );
          final words = tester.widget<RichText>(find.byType(RichText).first);
          inks.add(words.text.style!.color!);
        }
        expect(inks.first, inks.last);
      });
    }
  }
}
