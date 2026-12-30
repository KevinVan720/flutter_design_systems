/// The fonts of Cyberpunk. They are in the package.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package the fonts are in, or null when the app has them itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? cyberdeckFontPackage = 'cyberdeck_ui';

/// The font of Cyberpunk: Saira, narrow in titles and labels.
const String cyberdeckFontFamily = 'Saira';

/// The font for codes, times and numbers: Share Tech Mono.
const String cyberdeckMonoFontFamily = 'Share Tech Mono';

/// The font for Arabic: Noto Kufi Arabic. Every text style uses it for Arabic
/// letters.
const String cyberdeckArabicFontFamily = 'Noto Kufi Arabic';

const Map<String, String> _files = {
  cyberdeckFontFamily: 'Saira-Variable.ttf',
  cyberdeckMonoFontFamily: 'ShareTechMono-Regular.ttf',
  cyberdeckArabicFontFamily: 'NotoKufiArabic-Variable.ttf',
};

/// The name Flutter knows the font [family] by, such as
/// `packages/cyberdeck_ui/Saira`, for a test that loads the fonts itself.
///
/// ```dart
/// final loader = FontLoader(cyberdeckRegisteredFamily(cyberdeckFontFamily));
/// ```
String cyberdeckRegisteredFamily(String family) => cyberdeckFontPackage == null
    ? family
    : 'packages/$cyberdeckFontPackage/$family';

/// Loads the fonts and the icons in a widget test. An app doesn't need it.
///
/// ```dart
/// setUpAll(cyberdeckLoadFonts);
/// ```
Future<void> cyberdeckLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: file) in _files.entries)
    cyberdeckRegisteredFamily(family): [
      cyberdeckFontPackage == null
          ? 'assets/fonts/$file'
          : 'packages/$cyberdeckFontPackage/assets/fonts/$file',
    ],
  // The family Lucide's icons name, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
