import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import 'theme.dart';

/// Loads Polariscope's typefaces in a widget test, which otherwise draws its
/// test font.
///
/// An app doesn't need it: Flutter loads a package's fonts by itself. A file
/// that can't be loaded is reported, and the others still load.
///
/// ```dart
/// setUpAll(polariscopeLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> polariscopeLoadFonts() => rawLoadFonts({
  'packages/$polariscopeFontPackage/$polariscopeFontFamily': [
    'packages/$polariscopeFontPackage/assets/fonts/Archivo.ttf',
  ],
  'packages/$polariscopeFontPackage/$polariscopeCodeFontFamily': [
    'packages/$polariscopeFontPackage/assets/fonts/AzeretMono-Regular.ttf',
  ],
});
