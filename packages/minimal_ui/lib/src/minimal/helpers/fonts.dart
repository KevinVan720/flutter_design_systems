// Where Minimal's bundled typefaces and sign-in marks are found: the
// package's name and a family's registered name under it. Glue for the parts
// and the tests, not for an app.
library;

/// The package that has Minimal's fonts and sign-in logos; null when your app
/// has them.
// ignore: unnecessary_nullable_for_final_variable_declarations, null where an app bundles the fonts itself.
const String? minimalFontPackage = 'minimal_ui';

/// The name under which Flutter knows the font [family].
String minimalFontFamily(String family) => minimalFontPackage == null
    ? family
    : 'packages/$minimalFontPackage/$family';
