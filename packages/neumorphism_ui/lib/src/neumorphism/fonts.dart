/// Neumorphism's fonts, with [neumorphicLoadFonts] to load them in a test.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import 'helpers/fonts.dart';

/// The files of each font.
const Map<String, List<String>> _faces = {
  'Manrope': [
    'Manrope-250',
    'Manrope-300',
    'Manrope-400',
    'Manrope-500',
    'Manrope-600',
    'Manrope-700',
    'Manrope-800',
  ],
  // Code, monospaced: a browser has no such typeface to give.
  'Red Hat Mono': ['RedHatMono-Regular'],
};

/// Loads Neumorphism's fonts and icons in a widget test, which otherwise draws
/// text in its own test font. An app doesn't need it.
///
/// A font that can't be loaded is reported, and the others still load.
///
/// ```dart
/// setUpAll(neumorphicLoadFonts);
/// ```
Future<void> neumorphicLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    neumorphicFontFamily(family): [
      for (final file in files)
        neumorphicFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$neumorphicFontPackage/assets/fonts/$file.ttf',
    ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
