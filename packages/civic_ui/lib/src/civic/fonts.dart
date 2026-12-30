/// The fonts of Civic.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package with Civic's fonts; null when the app brings them itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? civicFontPackage = 'civic_ui';

/// The name under which Flutter knows [family], such as
/// `packages/civic_ui/AtkinsonNext`.
///
/// ```dart
/// final loader = FontLoader(civicFontFamily('AtkinsonNext'))..addFont(bytes);
/// await loader.load();
/// ```
String civicFontFamily(String family) =>
    civicFontPackage == null ? family : 'packages/$civicFontPackage/$family';

/// The fonts and their files.
const Map<String, List<String>> _faces = {
  'AtkinsonNext': [
    'AtkinsonNext-400',
    'AtkinsonNext-400Italic',
    'AtkinsonNext-700',
  ],
  'AtkinsonMono': ['AtkinsonMono-400', 'AtkinsonMono-700'],
  'NotoSansArabic': ['NotoSansArabic-400', 'NotoSansArabic-700'],
  'Fraunces': ['Fraunces-600', 'Fraunces-700'],
};

/// Loads Civic's fonts and icons in a widget test. An app doesn't need it:
/// Flutter loads a package's fonts itself.
///
/// `flutter_test` draws text in its own test font until a test loads others, as
/// one with goldens does:
///
/// ```dart
/// setUpAll(civicLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load.
Future<void> civicLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    civicFontFamily(family): [
      for (final file in files)
        civicFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$civicFontPackage/assets/fonts/$file.ttf',
    ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
