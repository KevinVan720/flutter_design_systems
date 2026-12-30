/// The fonts of the package.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package of the fonts and icons, for `TextStyle.package` and
/// `IconData.fontPackage`.
const String expressiveFontPackage = 'material_expressive_ui';

/// The name of a font of this package for a [TextStyle]:
/// `packages/material_expressive_ui/RobotoFlex` for `RobotoFlex`.
///
/// ```dart
/// final loader = FontLoader(expressiveFontFamily('RobotoFlex'))..addFont(bytes);
/// await loader.load();
/// ```
String expressiveFontFamily(String family) =>
    'packages/$expressiveFontPackage/$family';

/// The font for code: monospaced, one weight, Latin only.
const String expressiveCodeFamily = 'RobotoMono';

/// Loads the fonts and icons in a widget test, which otherwise draws its test
/// font.
///
/// An app doesn't need it: Flutter loads a package's fonts by itself. A file
/// that can't be loaded is reported, and the others still load.
///
/// ```dart
/// setUpAll(expressiveLoadFonts);
/// ```
Future<void> expressiveLoadFonts() => rawLoadFonts({
  for (final (family, files) in const [
    ('RobotoFlex', ['RobotoFlex.ttf']),
    (expressiveCodeFamily, ['RobotoMono-Regular.ttf']),
    ('Jost', ['Jost-400.ttf', 'Jost-500.ttf', 'Jost-600.ttf']),
    ('MaterialSymbolsRounded', ['MaterialSymbolsRounded.ttf']),
  ])
    expressiveFontFamily(family): [
      for (final file in files)
        'packages/$expressiveFontPackage/assets/fonts/$file',
    ],
});
