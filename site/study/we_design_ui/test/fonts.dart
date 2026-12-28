import 'package:flutter/services.dart';
import 'package:stint_we_design/fonts.dart';

Future<void>? _fonts;

/// The fonts of this app, and Roboto by the name a Mac's own face has, which the
/// tests have no file of: the letters they draw without one are twice as wide.
Future<void> loadTestFonts() => _fonts ??= () async {
  await loadWeDesignSiteFonts();
  final loader = FontLoader('.AppleSystemUIFont');
  for (final weight in const ['Regular', 'Medium']) {
    loader.addFont(
      rootBundle.load('packages/stint_we_design/assets/Roboto-$weight.ttf'),
    );
  }
  await loader.load();
}();
