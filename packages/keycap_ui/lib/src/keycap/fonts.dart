/// Keycap's fonts, and [keycapLoadFonts], which loads them in a test.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that Keycap's fonts come from; null if the app has them itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? keycapFontPackage = 'keycap_ui';

/// The name of Keycap's font, Rubik, for Latin, Arabic, Hebrew and Cyrillic
/// text.
const String keycapFontFamily = 'Rubik';

/// The height of a capital letter in Rubik, as a share of the font size.
const double keycapCapHeightFactor = 0.7;

const Map<int, String> _weights = {
  400: 'Rubik-Regular.ttf',
  500: 'Rubik-Medium.ttf',
  600: 'Rubik-SemiBold.ttf',
};

/// The name of the font for code, Sono, for Latin text in one weight.
const String keycapCodeFontFamily = 'Sono';

/// The name by which Flutter knows the font [family], such as
/// "packages/keycap_ui/Rubik". Use it in a test that loads the font itself.
///
/// ```dart
/// final loader = FontLoader(keycapRegisteredFamily(keycapFontFamily));
/// ```
String keycapRegisteredFamily(String family) =>
    keycapFontPackage == null ? family : 'packages/$keycapFontPackage/$family';

/// Loads Keycap's fonts and icons in a widget test, which otherwise draws text
/// in its own test font. An app doesn't need it.
///
/// A font that can't be loaded is reported, and the others still load.
///
/// ```dart
/// setUpAll(keycapLoadFonts);
/// ```
Future<void> keycapLoadFonts() => rawLoadFonts({
  keycapRegisteredFamily(keycapFontFamily): [
    for (final file in _weights.values)
      keycapFontPackage == null
          ? 'assets/fonts/$file'
          : 'packages/$keycapFontPackage/assets/fonts/$file',
  ],
  keycapRegisteredFamily(keycapCodeFontFamily): const [
    keycapFontPackage == null
        ? 'assets/fonts/Sono-Regular.ttf'
        : 'packages/$keycapFontPackage/assets/fonts/Sono-Regular.ttf',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
