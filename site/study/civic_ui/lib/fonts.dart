import 'package:flutter/services.dart';
import 'package:civic_ui/civic_ui.dart' show civicLoadFonts;

Future<void>? _fonts;

/// Loads Civic's own faces and the one its presets set words in. An app that
/// copies a preset lists its file under `fonts:` in its pubspec instead.
Future<void> loadCivicSiteFonts() => _fonts ??= Future.wait([
  civicLoadFonts(),
  _load('Overpass', 'Overpass.ttf'),
]).then((_) {});

Future<void> _load(String family, String file) => (FontLoader(
  family,
)..addFont(rootBundle.load('packages/stint_civic/assets/$file'))).load();
