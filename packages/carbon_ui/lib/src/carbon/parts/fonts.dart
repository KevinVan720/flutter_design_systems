/// The names of Carbon's fonts, and the package that has them.
library;

/// The package with the fonts, for `TextStyle.package`. It is null in an app
/// that copied Carbon's code and has the fonts itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? carbonFontPackage = 'carbon_ui';

/// The font for text: IBM Plex Sans (OFL 1.1) in Light, Regular and SemiBold,
/// with Latin, Cyrillic and Greek. Other languages use the platform's font,
/// except for Arabic; see [carbonArabicFamily].
const String carbonTextFamily = 'IBM Plex Sans';

/// The font for code: IBM Plex Mono (OFL 1.1), Regular.
const String carbonMonoFamily = 'IBM Plex Mono';

/// The font for Arabic: IBM Plex Sans Arabic (OFL 1.1) in Regular and SemiBold.
/// Every text style falls back to it.
const String carbonArabicFamily = 'IBM Plex Sans Arabic';

/// The height of IBM Plex Sans's capital letters as a share of the font size,
/// for `RawCapCenter`.
const double carbonTextCapHeightFactor = 0.698;

/// The full name of [family] in Flutter, such as `packages/carbon_ui/IBM Plex
/// Sans`.
String carbonRegisteredFamily(String family) =>
    carbonFontPackage == null ? family : 'packages/$carbonFontPackage/$family';
