// Where Neumorphism's bundled faces are found: the package's own name, which the package's build writes in, and a
// family's registered name under it. Glue for the parts and the tests, not for an app.
library;

/// The package that Neumorphism's fonts come from; null if the app has them
/// itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? neumorphicFontPackage = 'neumorphism_ui';

/// The name by which Flutter knows the font [family], such as
/// "packages/neumorphism_ui/Manrope".
String neumorphicFontFamily(String family) => neumorphicFontPackage == null
    ? family
    : 'packages/$neumorphicFontPackage/$family';
