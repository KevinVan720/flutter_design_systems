import 'package:gloss_ui/gloss_ui.dart' show glossLoadFonts;

import 'design/presets/porcelain.dart';

Future<void>? _fonts;

/// Loads every face the styles use, once. [asset] is where the app that runs
/// has the second one: under this package in a host, by its own name alone.
Future<void> loadGlossSiteFonts({
  String asset = 'packages/stint_gloss/assets/IBMPlexSans.ttf',
}) =>
    _fonts ??= Future.wait([glossLoadFonts(), loadPorcelainFonts(asset: asset)])
        .then((_) {});
