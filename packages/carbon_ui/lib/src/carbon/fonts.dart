/// Carbon's typefaces, IBM Plex, and loading them in tests.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import 'icons.dart' show carbonIconFamily;
import 'parts/fonts.dart';

const Map<String, Map<int, String>> _faces = {
  carbonTextFamily: {
    300: 'IBMPlexSans-300.ttf',
    400: 'IBMPlexSans-400.ttf',
    600: 'IBMPlexSans-600.ttf',
  },
  carbonMonoFamily: {400: 'IBMPlexMono-400.ttf'},
  carbonIconFamily: {400: 'CarbonIcons.ttf'},
  carbonArabicFamily: {
    400: 'IBMPlexSansArabic-400.ttf',
    600: 'IBMPlexSansArabic-600.ttf',
  },
};

/// Loads Carbon's typefaces and icons in a widget test, which otherwise draws
/// its test font.
///
/// An app doesn't need it: Flutter loads a package's fonts by itself. A file
/// that can't be loaded is reported, and the others still load.
///
/// ```dart
/// setUpAll(carbonLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> carbonLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    carbonRegisteredFamily(family): [
      for (final file in files.values)
        carbonFontPackage == null
            ? 'assets/fonts/$file'
            : 'packages/$carbonFontPackage/assets/fonts/$file',
    ],
});
