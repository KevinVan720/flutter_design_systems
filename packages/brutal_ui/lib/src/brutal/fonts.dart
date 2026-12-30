/// Brutalism's fonts.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that has the fonts, for `TextStyle.package`; null when the app
/// has them itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? brutalFontPackage = 'brutal_ui';

/// Brutalism's font: Space Grotesk, in all weights from 300 to 700.
const String brutalFontFamily = 'SpaceGrotesk';

/// The height of the capitals of Space Grotesk, as a part of its size, by which
/// labels are centred.
const double brutalCapHeightFactor = 0.7;

/// The font for code: Space Mono, in one weight (400). It has Latin letters,
/// punctuation, arrows and lines for boxes; the device's fonts have the rest.
const String brutalCodeFontFamily = 'SpaceMono';

/// The name by which Flutter knows [family]: `packages/brutal_ui/SpaceGrotesk`
/// from the package, or `SpaceGrotesk` when the app has the font itself. A test
/// that loads a font uses it.
///
/// ```dart
/// final loader = FontLoader(brutalRegisteredFamily(brutalFontFamily)) ..addFont(rootBundle.load('assets/fonts/SpaceGrotesk.ttf')); await loader.load();
/// ```
String brutalRegisteredFamily(String family) =>
    brutalFontPackage == null ? family : 'packages/$brutalFontPackage/$family';

/// Loads Brutalism's fonts for a widget test, such as one that compares
/// pictures.
///
/// An app doesn't need it, because Flutter loads the fonts of a package itself.
///
/// ```dart
/// setUpAll(brutalLoadFonts);
/// ```
///
/// A font that can't be loaded is reported, and the others are still loaded.
Future<void> brutalLoadFonts() => rawLoadFonts({
  brutalRegisteredFamily(brutalFontFamily): const [
    brutalFontPackage == null
        ? 'assets/fonts/SpaceGrotesk.ttf'
        : 'packages/$brutalFontPackage/assets/fonts/SpaceGrotesk.ttf',
  ],
  brutalRegisteredFamily(brutalCodeFontFamily): const [
    brutalFontPackage == null
        ? 'assets/fonts/SpaceMono-Regular.ttf'
        : 'packages/$brutalFontPackage/assets/fonts/SpaceMono-Regular.ttf',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
