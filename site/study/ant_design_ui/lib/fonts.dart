import 'package:ant_design_ui/ant_design_ui.dart' show antLoadFonts;
import 'package:flutter/services.dart';

Future<void>? _fonts;

/// Loads the package's face for code, and Roboto in the two weights Ant Design
/// writes in. It is one of the system faces Ant Design names; a browser gives
/// Flutter its regular weight alone.
Future<void> loadAntDesignSiteFonts() =>
    _fonts ??= Future.wait([antLoadFonts(), _roboto()]).then((_) {});

Future<void> _roboto() {
  final loader = FontLoader('Roboto');
  for (final weight in const ['Regular', 'SemiBold']) {
    loader.addFont(
      rootBundle.load('packages/stint_ant_design/assets/Roboto-$weight.ttf'),
    );
  }
  return loader.load();
}
