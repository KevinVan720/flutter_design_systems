/// Appliance's fonts, Barlow and Overpass Mono, and [applianceLoadFonts] for
/// tests.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that has the fonts; null when the app itself has them.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? applianceFontPackage = 'appliance_ui';

/// The font of all text: Barlow, in Regular, Medium and SemiBold.
const String applianceFontFamily = 'Barlow';

/// The height of Barlow's capitals, as a part of the font size. Labels are
/// centred by it.
const double applianceCapHeightFactor = 0.7;

const Map<int, String> _weights = {
  400: 'Barlow-Regular.ttf',
  500: 'Barlow-Medium.ttf',
  600: 'Barlow-SemiBold.ttf',
};

/// The font for code, in which all letters are equally wide: Overpass Mono, in
/// one weight. It has Latin letters, arrows and lines.
const String applianceCodeFontFamily = 'OverpassMono';

/// The name under which Flutter knows the font [family]:
/// `packages/appliance_ui/Barlow` for Barlow. A test that loads the font itself
/// needs it.
///
/// ```dart
/// final loader = FontLoader(applianceRegisteredFamily(applianceFontFamily));
/// ```
String applianceRegisteredFamily(String family) => applianceFontPackage == null
    ? family
    : 'packages/$applianceFontPackage/$family';

/// Loads Appliance's fonts and Lucide's icons in a test, so that a golden shows
/// them. An app doesn't need it. A font that can't be loaded is reported, and
/// the others still load.
///
/// ```dart
/// setUpAll(applianceLoadFonts);
/// ```
Future<void> applianceLoadFonts() => rawLoadFonts({
  applianceRegisteredFamily(applianceFontFamily): [
    for (final file in _weights.values)
      applianceFontPackage == null
          ? 'assets/fonts/$file'
          : 'packages/$applianceFontPackage/assets/fonts/$file',
  ],
  applianceRegisteredFamily(applianceCodeFontFamily): const [
    applianceFontPackage == null
        ? 'assets/fonts/OverpassMono-Regular.ttf'
        : 'packages/$applianceFontPackage/assets/fonts/OverpassMono-Regular.ttf',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
