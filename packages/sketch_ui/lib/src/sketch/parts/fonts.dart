/// Sketch's fonts, for components of your own.
library;

/// The package that Sketch's fonts are in. If you copy Sketch's code into your
/// app and add the fonts there, set it to null.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? sketchFontPackage = 'sketch_ui';

/// The font for titles, labels and buttons: Caveat (OFL) in Bold, with Latin
/// and Cyrillic. Other languages use the platform's font, except for Arabic;
/// see [sketchArabicFamily].
const String sketchHandFamily = 'Caveat';

/// The font for text, fields and numbers: Shantell Sans (OFL) in Regular and
/// Bold, with Latin, Vietnamese and Cyrillic. Other languages use the
/// platform's font, except for Arabic; see [sketchArabicFamily].
const String sketchTextFamily = 'Shantell Sans';

/// The font for Arabic: Noto Sans Arabic (OFL) in Regular and Bold. Every text
/// style falls back to it.
const String sketchArabicFamily = 'Noto Sans Arabic';

/// The font for code: Fantasque Sans Mono (OFL) in Regular, with Latin letters.
const String sketchCodeFamily = 'Fantasque Sans Mono';

/// The height of Caveat's capital letters as a share of the font size, for
/// `RawCapCenter`.
const double sketchHandCapHeightFactor = 0.61;

/// The height of Shantell Sans's capital letters as a share of the font size,
/// for `RawCapCenter`.
const double sketchTextCapHeightFactor = 0.7;

/// How much larger Caveat has to be to look as large as Shantell Sans.
const double sketchHandSizeAdjust = 1.325;

/// The name by which Flutter knows [family], for a test that loads the font
/// itself.
String sketchRegisteredFamily(String family) =>
    sketchFontPackage == null ? family : 'packages/$sketchFontPackage/$family';
