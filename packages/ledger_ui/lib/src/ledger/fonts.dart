/// Where Ledger's fonts come from, and how a test loads them.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that holds Ledger's fonts; null if the app holds them itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? ledgerFontPackage = 'ledger_ui';

/// The name under which Flutter knows [family], for a test that loads a font
/// itself.
///
/// ```dart
/// final loader = FontLoader(ledgerFontFamily('PlexMono'))..addFont(bytes);
/// await loader.load();
/// ```
String ledgerFontFamily(String family) =>
    ledgerFontPackage == null ? family : 'packages/$ledgerFontPackage/$family';

/// Ledger's fonts and their files in `assets/fonts/`.
const Map<String, List<String>> _faces = {
  'InterTight': ['InterTight-Variable'],
  'InstrumentSerif': ['InstrumentSerif-Regular', 'InstrumentSerif-Italic'],
  'PlexMono': ['PlexMono-Regular', 'PlexMono-Medium'],
};

/// Loads Ledger's fonts and icons in a widget test. An app doesn't need it.
///
/// A font that can't be loaded is reported, and the others are loaded all the
/// same.
///
/// ```dart
/// setUpAll(ledgerLoadFonts);
/// ```
Future<void> ledgerLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    ledgerFontFamily(family): [
      for (final file in files)
        ledgerFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$ledgerFontPackage/assets/fonts/$file.ttf',
    ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
