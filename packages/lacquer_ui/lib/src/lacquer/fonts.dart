/// Art Deco's fonts.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that contains the fonts, or null when the app contains them
/// itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? lacquerFontPackage = 'lacquer_ui';

/// The font for titles and numbers: Marcellus.
const String lacquerDisplayFamily = 'Marcellus';

/// The font for text: Jost.
const String lacquerTextFamily = 'Jost';

/// The font for Arabic: Amiri. The two other fonts fall back to it.
const String lacquerArabicFamily = 'Amiri';

/// The font for code: Courier Prime, which has only Latin letters.
const String lacquerCodeFamily = 'Courier Prime';

/// The height of capitals in Jost and Marcellus, as a part of the font size.
/// Labels are centred by it.
const double lacquerCapHeightFactor = 0.7;

const Map<String, List<String>> _faces = {
  lacquerDisplayFamily: ['Marcellus-Regular.ttf'],
  lacquerTextFamily: ['Jost-400.ttf', 'Jost-500.ttf', 'Jost-600.ttf'],
  lacquerArabicFamily: ['Amiri-Regular.ttf'],
  lacquerCodeFamily: ['CourierPrime-Regular.ttf'],
};

/// The name by which Flutter knows [family], for a test that loads the font
/// itself.
///
/// ```dart
/// final loader = FontLoader(lacquerRegisteredFamily(lacquerTextFamily));
/// ```
String lacquerRegisteredFamily(String family) => lacquerFontPackage == null
    ? family
    : 'packages/$lacquerFontPackage/$family';

/// Loads Art Deco's fonts and icons in a widget test, which otherwise draws its
/// own test font.
///
/// An app doesn't need it: Flutter loads a package's fonts by itself. A file
/// that can't be loaded is reported, and the others still load.
///
/// ```dart
/// setUpAll(lacquerLoadFonts);
/// ```
Future<void> lacquerLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    lacquerRegisteredFamily(family): [
      for (final file in files)
        lacquerFontPackage == null
            ? 'assets/fonts/$file'
            : 'packages/$lacquerFontPackage/assets/fonts/$file',
    ],
  // The family Lucide's icons name, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
