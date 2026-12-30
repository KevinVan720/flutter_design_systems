/// The bundled fonts. The `fluent2_design_ui` package brings its own. An app that copies this source bundles them
/// itself and sets [fluent2FontPackage] to null.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that bundles the fonts; null when the app does.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? fluent2FontPackage = 'fluent2_design_ui';

/// [family] under the name Flutter registers it by, such as `packages/fluent2_design_ui/Fluent2 Text`.
///
/// ```dart
/// final loader = FontLoader(fluent2FontFamily('Fluent2 Text'))..addFont(bytes);
/// await loader.load();
/// ```
String fluent2FontFamily(String family) => fluent2FontPackage == null
    ? family
    : 'packages/$fluent2FontPackage/$family';

/// The font for code: monospaced, one weight, Latin only.
const String fluent2CodeFamily = 'Cascadia Mono';

/// The bundled fonts by family, each file's name under `assets/fonts/`.
const Map<String, List<String>> _faces = {
  'Fluent2 Text': [
    'Fluent2Text-Regular',
    'Fluent2Text-Semibold',
    'Fluent2Text-Bold',
  ],
  fluent2CodeFamily: ['CascadiaMono-Regular'],
  'Fluent2Icons': ['Fluent2Icons-Regular'],
  'Fluent2IconsFilled': ['Fluent2Icons-Filled'],
};

/// Loads the bundled fonts in a widget test.
///
/// An app doesn't need it: Flutter loads a package's fonts itself. `flutter_test` draws text in its own test font until
/// a test loads others, as one with goldens does:
///
/// ```dart
/// setUpAll(fluent2LoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still load.
Future<void> fluent2LoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    fluent2FontFamily(family): [
      for (final file in files)
        fluent2FontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$fluent2FontPackage/assets/fonts/$file.ttf',
    ],
});
