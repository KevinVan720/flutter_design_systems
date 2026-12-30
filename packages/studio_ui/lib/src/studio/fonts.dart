/// [studioLoadFonts], which loads Studio's fonts for tests.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import 'parts/fonts.dart';

const List<(String, int)> _faces = [
  ('Barlow-Regular.ttf', 400),
  ('Barlow-Medium.ttf', 500),
  ('Barlow-SemiBold.ttf', 600),
  ('Barlow-Bold.ttf', 700),
];

/// Loads Studio's fonts, and the icons ([LucideIcons]), in a widget test.
///
/// An app doesn't need it, as Flutter loads a package's fonts itself.
/// `flutter_test` doesn't, and draws text in its test font until a test loads
/// them:
///
/// ```dart
/// setUpAll(studioLoadFonts);
/// ```
///
/// When a font file can't be loaded, it reports the name and goes on with the
/// others.
Future<void> studioLoadFonts() => rawLoadFonts({
  studioRegisteredFamily(studioFontFamily): [
    for (final (file, _) in _faces)
      studioFontPackage == null
          ? 'assets/fonts/$file'
          : 'packages/$studioFontPackage/assets/fonts/$file',
  ],
  studioRegisteredFamily('NotoSansArabic'): const [
    studioFontPackage == null
        ? 'assets/fonts/NotoSansArabic-400.ttf'
        : 'packages/$studioFontPackage/assets/fonts/NotoSansArabic-400.ttf',
  ],
  studioRegisteredFamily(studioCodeFontFamily): const [
    studioFontPackage == null
        ? 'assets/fonts/OverpassMono-Regular.ttf'
        : 'packages/$studioFontPackage/assets/fonts/OverpassMono-Regular.ttf',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
