import 'package:ant_design_ui/ant_design_ui.dart' show antLoadFonts;
import 'package:flutter/services.dart';

Future<void>? _fonts;

/// Loads the package's face for code, Roboto in the two weights Ant Design
/// writes in, and the face its preset sets words in. Roboto is one of the
/// system faces Ant Design names; a browser gives Flutter its regular weight
/// alone. An app that copies the preset lists its file under `fonts:` in its
/// pubspec instead.
Future<void> loadAntDesignSiteFonts() => _fonts ??= Future.wait([
  antLoadFonts(),
  _load('Roboto', ['Roboto-Regular.ttf', 'Roboto-SemiBold.ttf']),
  _load('Nunito', ['Nunito.ttf']),
]).then((_) {});

Future<void> _load(String family, List<String> files) {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(rootBundle.load('packages/stint_ant_design/assets/$file'));
  }
  return loader.load();
}
