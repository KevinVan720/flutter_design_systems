import 'package:flutter/services.dart';
import 'package:minimal_ui/minimal_ui.dart' show minimalLoadFonts;

Future<void>? _fonts;

/// Loads Minimal's own faces and the seven its presets set words in.
/// An app that copies a preset lists its file under `fonts:` in its pubspec
/// instead.
Future<void> loadMinimalSiteFonts() => _fonts ??= Future.wait([
  minimalLoadFonts(),
  _load('Bodoni Moda', 'BodoniModa.ttf'),
  _load('Outfit', 'Outfit.ttf'),
  _load('Inter Tight', 'InterTight.ttf'),
  _load('Cabin', 'Cabin.ttf'),
  _load('Plus Jakarta Sans', 'PlusJakartaSans.ttf'),
  _load('Open Sans', 'OpenSans.ttf'),
  _load('Literata', 'Literata.ttf'),
]).then((_) {});

Future<void> _load(String family, String file) => (FontLoader(
  family,
)..addFont(rootBundle.load('packages/stint_minimal/assets/$file'))).load();
