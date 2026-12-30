/// Frosted's fonts: Bricolage Grotesque and DM Sans, and DM Mono for code. They
/// come with the package.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that has the fonts, or null when your app has them itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? frostedFontPackage = 'frosted_ui';

/// The name under which Flutter knows a [family] from this package, such as
/// `packages/frosted_ui/DMSans`. A test that loads the fonts itself uses it
/// too.
///
/// ```dart
/// final loader = FontLoader(frostedFontFamily('DMSans'))..addFont(bytes);
/// await loader.load();
/// ```
String frostedFontFamily(String family) => frostedFontPackage == null
    ? family
    : 'packages/$frostedFontPackage/$family';

/// The font for code, with letters of equal width. It has one weight, and only
/// Latin letters.
const String frostedCodeFamily = 'DMMono';

/// The fonts of the package, and their files in `assets/fonts/`.
const Map<String, List<String>> _faces = {
  'BricolageGrotesque': ['BricolageGrotesque-Variable'],
  'DMSans': ['DMSans-Variable'],
  frostedCodeFamily: ['DMMono-Regular'],
};

/// Loads Frosted's fonts and icons in a widget test, where text otherwise has
/// the font of the test.
///
/// An app doesn't need it: Flutter loads the fonts of a package by itself.
///
/// ```dart
/// setUpAll(frostedLoadFonts);
/// ```
///
/// A file that can't be loaded is reported by its name, and the others are
/// still loaded.
Future<void> frostedLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    frostedFontFamily(family): [
      for (final file in files)
        frostedFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$frostedFontPackage/assets/fonts/$file.ttf',
    ],
  // The family `FrostedGlyphs` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
