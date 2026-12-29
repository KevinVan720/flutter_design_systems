import 'package:flutter/services.dart';
import 'package:lacquer_ui/lacquer_ui.dart' show lacquerLoadFonts;

Future<void>? _fonts;

/// Loads Art Deco's own faces and the three its presets set words in. An app
/// that copies a preset lists its files under `fonts:` in its pubspec instead.
Future<void> loadLacquerSiteFonts() => _fonts ??= Future.wait([
  lacquerLoadFonts(),
  _load('Playfair Display', 'PlayfairDisplay.ttf'),
  _load('Inter', 'Inter.ttf'),
  _load('Poiret One', 'PoiretOne.ttf'),
]).then((_) {});

Future<void> _load(String family, String file) => (FontLoader(
  family,
)..addFont(rootBundle.load('packages/stint_lacquer/assets/$file'))).load();
