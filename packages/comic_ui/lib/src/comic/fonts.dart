/// Comic's fonts.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that contains Comic's fonts, or null when your app contains them
/// itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, null where an app bundles the fonts itself.
const String? comicFontPackage = 'comic_ui';

/// The full name of the font [family], for a [TextStyle] or a test that loads
/// it.
///
/// ```dart
/// final loader = FontLoader(comicFontFamily('ShantellSans'))..addFont(bytes);
/// await loader.load();
/// ```
String comicFontFamily(String family) =>
    comicFontPackage == null ? family : 'packages/$comicFontPackage/$family';

/// The font for code, Recursive Mono, in one weight and for Latin letters.
const String comicCodeFontFamily = 'RecursiveMono';

/// The bundled font files, by family.
const Map<String, List<String>> _faces = {
  'Bangers': ['Bangers-Regular'],
  'ShantellSans': [
    'ShantellSans-400',
    'ShantellSans-500',
    'ShantellSans-600',
    'ShantellSans-700',
    'ShantellSans-800',
  ],
  comicCodeFontFamily: ['RecursiveMono-Regular'],
};

/// Loads Comic's fonts and icons in a widget test, which otherwise draws its
/// test font.
///
/// An app doesn't need it: Flutter loads a package's fonts by itself. A file
/// that can't be loaded is reported, and the others still load.
///
/// ```dart
/// setUpAll(comicLoadFonts);
/// ```
Future<void> comicLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    comicFontFamily(family): [
      for (final file in files)
        comicFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$comicFontPackage/assets/fonts/$file.ttf',
    ],
  // The family `ComicGlyphs` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
