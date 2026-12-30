/// The names of Studio's fonts.
library;

/// The package that holds the fonts, for `TextStyle.package`; null when the app
/// holds them.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? studioFontPackage = 'studio_ui';

/// The font of all text: Barlow, in the weights 400 to 700.
const String studioFontFamily = 'Barlow';

/// The height of Barlow's capitals, as a part of the font size. Labels are
/// centred by it.
const double studioCapHeightFactor = 0.7;

/// The font of code: Overpass Mono, in the weight 400. All its letters have
/// equal width.
const String studioCodeFontFamily = 'OverpassMono';

/// The name by which Flutter knows [family], for a test that loads the font
/// itself.
String studioRegisteredFamily(String family) =>
    studioFontPackage == null ? family : 'packages/$studioFontPackage/$family';
