/// Claymorphism's fonts: Rubik for text and Sono for code. They come with the
/// package.
library;

import 'dart:ui' show FontVariation, FontWeight;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that Claymorphism's fonts come from; null if the app has them
/// itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? clayFontPackage = 'clay_ui';

/// The name of Claymorphism's font, Rubik, for Latin, Cyrillic and Hebrew text.
const String clayFontFamily = 'Rubik';

/// The name of the font for code, Sono, for Latin text in one weight.
const String clayCodeFontFamily = 'Sono';

/// The height of a capital letter in Rubik, as a share of the font size.
const double clayCapHeightFactor = 0.70;

/// The name by which Flutter knows the font [family], such as
/// "packages/clay_ui/Rubik". Use it in a test that loads the font itself.
///
/// ```dart
/// final loader = FontLoader(clayRegisteredFamily(clayFontFamily));
/// ```
String clayRegisteredFamily(String family) =>
    clayFontPackage == null ? family : 'packages/$clayFontPackage/$family';

/// The font variation for [weight]. A text style in Rubik needs it as well as
/// its `fontWeight`.
///
/// ```dart
/// TextStyle(fontWeight: FontWeight.w600, fontVariations: clayWeight(FontWeight.w600))
/// ```
List<FontVariation> clayWeight(FontWeight weight) => [
  FontVariation.weight(weight.value.toDouble().clamp(300, 900)),
];

/// Loads Claymorphism's fonts and icons in a widget test, which otherwise draws
/// text in its own test font. An app doesn't need it.
///
/// A font that can't be loaded is reported, and the others still load.
///
/// ```dart
/// setUpAll(clayLoadFonts);
/// ```
Future<void> clayLoadFonts() => rawLoadFonts({
  clayRegisteredFamily(clayFontFamily): const [
    clayFontPackage == null
        ? 'assets/fonts/Rubik.ttf'
        : 'packages/$clayFontPackage/assets/fonts/Rubik.ttf',
  ],
  clayRegisteredFamily(clayCodeFontFamily): const [
    clayFontPackage == null
        ? 'assets/fonts/Sono-Mono.ttf'
        : 'packages/$clayFontPackage/assets/fonts/Sono-Mono.ttf',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
