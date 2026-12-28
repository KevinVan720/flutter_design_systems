// The example's Customize panel, at every setting it offers: the touch floor and labelled targets on every gallery
// page, by day and by night (ui_core's 40 px touch floor).

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

// ignore_for_file: avoid_relative_lib_imports — the gallery under test is the example app, not a package dependency.
import '../example/lib/kit_gallery/kit.dart';
import '../example/lib/gallery.dart';
import 'gallery_support.dart';
import 'palettes.dart';
import 'support.dart';

/// Every setting: each knob away from the look's own, each pair of your own colours, and every knob at once.
final Map<String, GalleryCustom> settings = {
  'high contrast': const GalleryCustom(highContrast: true),
  'standard': const GalleryCustom(density: GalleryDensity.standard),
  'compact': const GalleryCustom(density: GalleryDensity.compact),
  'shallow relief': const GalleryCustom(depth: .5),
  for (final pair in galleryColours)
    pair.name.toLowerCase(): GalleryCustom(colours: pair),
  'every knob': GalleryCustom(
    highContrast: true,
    density: GalleryDensity.compact,
    depth: .5,
    colours: galleryColours.first,
  ),
};

void main() {
  setUpAll(() async {
    await loadNeumorphicFonts();
    await loadBundledFonts();
  });

  void customize(GalleryCustom custom) {
    kitShownTheme = (brightness) => custom.theme('porcelain', brightness);
    addTearDown(() => kitShownTheme = null);
  }

  test('the panel untouched is the preset as designed', () {
    for (final b in Brightness.values) {
      expect(
        const GalleryCustom().theme('porcelain', b),
        neumorphicPaletteTheme('porcelain', b),
      );
    }
  });

  for (final MapEntry(key: name, value: custom) in settings.entries) {
    for (final page in galleryPages) {
      for (final b in Brightness.values) {
        testWidgets(
          '${page.id} by ${b == Brightness.light ? 'day' : 'night'}, $name: the guidelines hold',
          (tester) async {
            customize(custom);
            final semantics = tester.ensureSemantics();
            try {
              await pumpGalleryPage(tester, page, 'porcelain', b);
              final failed = <String>[];
              for (final (what, guideline) in [
                ('40 px targets', touchFloorTargets),
                ('labelled targets', labeledTapTargetGuideline),
              ]) {
                final result = await guideline.evaluate(tester);
                if (!result.passed) failed.add('$what: ${result.reason}');
              }
              expect(failed, isEmpty, reason: failed.join('\n'));
            } finally {
              semantics.dispose();
            }
          },
        );
      }
    }
  }
}
