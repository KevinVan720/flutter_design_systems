import 'package:flutter/services.dart';
import 'package:we_design_ui/we_design_ui.dart' show weLoadFonts;

Future<void>? _fonts;

/// Loads the package's face for code, and Roboto in the two weights WeUI writes
/// in. It stands for the system's own face, which a browser doesn't give
/// Flutter.
Future<void> loadWeDesignSiteFonts() =>
    _fonts ??= Future.wait([weLoadFonts(), _roboto()]).then((_) {});

Future<void> _roboto() {
  final loader = FontLoader('Roboto');
  for (final weight in const ['Regular', 'Medium']) {
    loader.addFont(
      rootBundle.load('packages/stint_we_design/assets/Roboto-$weight.ttf'),
    );
  }
  return loader.load();
}
