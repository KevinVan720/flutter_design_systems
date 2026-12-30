/// Sketch's fonts: Caveat for titles and labels, Shantell Sans for longer text,
/// Noto Sans Arabic for Arabic and Fantasque Sans Mono for code. They come with
/// the package (OFL).
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import 'parts/fonts.dart';

const Map<String, Map<int, String>> _faces = {
  sketchHandFamily: {700: 'Caveat-700.ttf'},
  sketchTextFamily: {
    400: 'ShantellSans-Calm-400.ttf',
    700: 'ShantellSans-Calm-700.ttf',
  },
  sketchArabicFamily: {
    400: 'NotoSansArabic-400.ttf',
    700: 'NotoSansArabic-700.ttf',
  },
  sketchCodeFamily: {400: 'FantasqueSansMono-Regular.ttf'},
};

/// Loads Sketch's fonts in a widget test.
///
/// An app doesn't need it, as Flutter loads a package's fonts itself. In a
/// widget test, text has a test font until this is called:
///
/// ```dart
/// setUpAll(sketchLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported, and the others still load.
///
/// {@category Theme}
Future<void> sketchLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    sketchRegisteredFamily(family): [
      for (final file in files.values)
        sketchFontPackage == null
            ? 'assets/fonts/$file'
            : 'packages/$sketchFontPackage/assets/fonts/$file',
    ],
});
