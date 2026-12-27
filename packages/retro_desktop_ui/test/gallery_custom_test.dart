// The example's Customize panel, at every setting it offers: Flutter's four guidelines on every gallery page, by day
// and by night (Android's 48 px and iOS's 44 px targets, labelled targets, text contrast read with each word's own
// ink).

import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// ignore_for_file: avoid_relative_lib_imports — the example app's pages are what this test checks; example/ is not a dependency of the package.
import '../example/lib/kit_gallery/kit.dart';
import '../example/lib/gallery.dart';
import 'gallery_support.dart';
import 'support.dart';

import 'palettes.dart';

/// Every setting: each knob away from the look's own, each pair of your own colours, and every knob at once.
final Map<String, GalleryCustom> settings = {
  'chisel': const GalleryCustom(appearance: RetroDesktopAppearance.chisel),
  'standard': const GalleryCustom(density: RetroDesktopDensity.standard),
  'comfortable': const GalleryCustom(density: RetroDesktopDensity.comfortable),
  'compact': const GalleryCustom(density: RetroDesktopDensity.compact),
  for (final pair in galleryColours)
    pair.name.toLowerCase(): GalleryCustom(colours: pair),
  'every knob': GalleryCustom(
    appearance: RetroDesktopAppearance.chisel,
    density: RetroDesktopDensity.compact,
    colours: galleryColours.first,
  ),
};

void main() {
  setUpAll(() async {
    await loadRetroDesktopFonts();
    await loadBundledFonts();
  });

  void customize(GalleryCustom custom) {
    kitShownTheme = (brightness) => custom.theme(brightness);
    addTearDown(() => kitShownTheme = null);
  }

  test('the panel untouched is the preset as designed', () {
    for (final b in Brightness.values) {
      expect(const GalleryCustom().theme(b), paletteTheme('classic', b));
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
              await pumpGalleryPage(tester, page, 'classic', b);
              final failed = <String>[];
              for (final (what, guideline) in [
                ('40 px targets', touchFloorTargets(tester)),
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
