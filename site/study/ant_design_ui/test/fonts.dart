import 'package:flutter/services.dart';
import 'package:stint_ant_design/fonts.dart';

Future<void>? _fonts;

/// The fonts of this app, and Roboto by the name a Mac's own face has, which the
/// tests have no file of: the letters they draw without one are twice as wide.
Future<void> loadTestFonts() => _fonts ??= () async {
  await loadAntDesignSiteFonts();
  final loader = FontLoader('.AppleSystemUIFont');
  for (final weight in const ['Regular', 'SemiBold']) {
    loader.addFont(
      rootBundle.load('packages/stint_ant_design/assets/Roboto-$weight.ttf'),
    );
  }
  await loader.load();
}();
