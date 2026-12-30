/// Gloss's typefaces.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that contains Gloss's typeface, or null when the app bundles it
/// itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? glossFontPackage = 'gloss_ui';

/// Gloss's typeface: Plus Jakarta Sans, with weights from 200 to 800.
const String glossFontFamily = 'PlusJakartaSans';

/// How tall Plus Jakarta Sans's capitals are, as a share of the font size.
/// `RawCapCenter` centres labels with it.
const double glossCapHeightFactor = 0.745;

/// The typeface for code: Red Hat Mono, in one weight, for Latin with accents.
const String glossCodeFontFamily = 'RedHatMono';

/// [family] as Flutter registers it: `packages/gloss_ui/PlusJakartaSans` from
/// the package, `PlusJakartaSans` when the app bundles it. A test that loads
/// the font itself uses this name.
///
/// ```dart
/// final loader = FontLoader(glossRegisteredFamily(glossFontFamily)) ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf')); await loader.load();
/// ```
String glossRegisteredFamily(String family) =>
    glossFontPackage == null ? family : 'packages/$glossFontPackage/$family';

/// Loads Gloss's fonts and its icons in a widget test that draws text, such as
/// a golden. An app doesn't need it.
///
/// ```dart
/// setUpAll(glossLoadFonts);
/// ```
///
/// A font that can't be loaded is reported, and the others still load.
Future<void> glossLoadFonts() => rawLoadFonts({
  glossRegisteredFamily(glossFontFamily): const [
    glossFontPackage == null
        ? 'assets/fonts/PlusJakartaSans.ttf'
        : 'packages/$glossFontPackage/assets/fonts/PlusJakartaSans.ttf',
  ],
  glossRegisteredFamily(glossCodeFontFamily): const [
    glossFontPackage == null
        ? 'assets/fonts/RedHatMono-Regular.ttf'
        : 'packages/$glossFontPackage/assets/fonts/RedHatMono-Regular.ttf',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
