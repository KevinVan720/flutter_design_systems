// The example's Customize panel, at every setting it offers: the tap-target guidelines on every gallery page, light and
// dark (the 40 px floor, labelled targets).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

// The panel is the example app's; a test reads its settings from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/kit_gallery/kit.dart';
import '../example/lib/gallery.dart';
import 'gallery_support.dart';
import 'palette_fixtures.dart';
import 'tiers.dart';

/// Every setting: each density away from the look's own, each brand colour of your own, and both at once.
final Map<String, GalleryCustom> settings = {
  'comfortable': const GalleryCustom(density: Fluent2Density.comfortable),
  'compact': const GalleryCustom(density: Fluent2Density.compact),
  for (final brand in galleryBrands)
    brand.name.toLowerCase(): GalleryCustom(brand: brand),
  'every setting': GalleryCustom(
    density: Fluent2Density.compact,
    brand: galleryBrands.first,
  ),
};

void main() {
  setUpAll(loadFluent2TestFonts);

  void customize(GalleryCustom custom) {
    kitShownTheme = custom.theme;
    addTearDown(() => kitShownTheme = null);
  }

  test("the panel untouched is Fluent 2's own theme as designed", () {
    for (final b in Brightness.values) {
      expect(const GalleryCustom().theme(b), testTheme('lapis', b));
    }
  });

  // Out of the package's leak tracking, as every preset but the first is (leakTestingIn): a setting changes colours
  // and measures, not which widgets a page makes; gallery_guidelines_test holds each page's disposal.
  // Every run checks the targets on each page under one setting, the settings turning over the pages, light and dark
  // in turn; the sweep, under the rest.
  final untracked = LeakTesting.settings.withIgnoredAll();
  final n = settings.length;
  for (final (s, MapEntry(key: name, value: custom))
      in settings.entries.indexed) {
    for (final (i, page) in galleryPages.indexed) {
      for (final b in Brightness.values) {
        final everyday = s == i % n && b == Brightness.values[(i ~/ n) % 2];
        testWidgets(
          '${page.id} ${b.name}, $name: the target guidelines hold',
          experimentalLeakTesting: untracked,
          tags: sweepUnless(everyday),
          (tester) async {
            customize(custom);
            final semantics = tester.ensureSemantics();
            try {
              await pumpGalleryPage(tester, page, 'lapis', b);
              final failed = <String>[];
              for (final (what, guideline) in [
                ('24 px targets (the floor)', touchFloorGuideline),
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
