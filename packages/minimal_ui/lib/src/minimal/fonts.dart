/// Minimal's typefaces, Geist and Geist Mono, and loading them in tests.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import 'helpers/fonts.dart';

/// The bundled font files, by family.
const Map<String, List<String>> _faces = {
  'Geist': ['Geist-400', 'Geist-500', 'Geist-600'],
  'GeistMono': ['GeistMono-400', 'GeistMono-500', 'GeistMono-600'],
};

/// Loads Minimal's typefaces and icons in a widget test, which otherwise draws
/// its test font.
///
/// An app doesn't need it: Flutter loads a package's fonts by itself. A file
/// that can't be loaded is reported, and the others still load.
///
/// ```dart
/// setUpAll(minimalLoadFonts);
/// ```
Future<void> minimalLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    minimalFontFamily(family): [
      for (final file in files)
        minimalFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$minimalFontPackage/assets/fonts/$file.ttf',
    ],
  // Lucide's families Minimal draws, as Flutter registers a package's fonts:
  // the 300 cut a glyph is re-cut onto, and the typeface's own.
  'packages/lucide_icons_flutter/Lucide300': const [
    'packages/lucide_icons_flutter/assets/build_font/LucideVariable-w300.ttf',
  ],
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
