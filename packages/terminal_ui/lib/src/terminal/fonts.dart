/// Terminal's fonts.
library;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that has the fonts.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? _termFontPackage = 'terminal_ui';

/// The font family of all text.
const String _termFontFamily = 'JetBrainsMono';

/// The font family for Hebrew, which the other one doesn't have.
const String _termFallbackFontFamily = 'LiberationMono';

/// A monospace font and the width of its characters.
///
/// Give one of your own to a theme's `font`. It must be monospace, or text
/// doesn't fit the grid.
///
/// ```dart
/// const plex = TermFont(family: 'IBMPlexMono', advance: 0.6);
/// final theme = TermThemeData.dark(font: plex);
/// ```
@immutable
class TermFont with Diagnosticable {
  /// The font [family], whose characters are [advance] times the font size
  /// wide.
  const TermFont({
    required this.family,
    required this.advance,
    this.package,
    this.fallback = const [],
  }) : assert(advance > 0, "A TermFont's advance is a width: above 0.");

  /// JetBrains Mono, which comes with the package, with Liberation Mono for
  /// Hebrew.
  static const jetBrainsMono = TermFont(
    family: _termFontFamily,
    advance: 0.6,
    package: _termFontPackage,
    fallback: [_termFallbackFontFamily],
  );

  /// The name of the font family in the app.
  final String family;

  /// The width of a character, as a share of the font size.
  final double advance;

  /// The package that has the font; null for one of the app's own.
  final String? package;

  /// The font families for characters it doesn't have. Their characters should
  /// be as wide.
  final List<String> fallback;

  @override
  bool operator ==(Object other) =>
      other is TermFont &&
      other.family == family &&
      other.advance == advance &&
      other.package == package &&
      listEquals(other.fallback, fallback);

  @override
  int get hashCode =>
      Object.hash(family, advance, package, Object.hashAll(fallback));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('family', family))
      ..add(DoubleProperty('advance', advance))
      ..add(StringProperty('package', package, defaultValue: null))
      ..add(IterableProperty<String>('fallback', fallback));
  }
}

/// The name Flutter knows [family] by.
String _termRegisteredFamily(String family) =>
    _termFontPackage == null ? family : 'packages/$_termFontPackage/$family';

/// The files of the fonts.
const Map<String, List<String>> _faces = {
  _termFontFamily: ['JetBrainsMonoNL-Regular', 'JetBrainsMonoNL-Bold'],
  _termFallbackFontFamily: ['LiberationMono-Regular', 'LiberationMono-Bold'],
};

/// Loads Terminal's fonts in a widget test, where Flutter doesn't. An app needs
/// no call.
///
/// ```dart
/// setUpAll(termLoadFonts);
/// ```
///
/// A file that can't be loaded is reported, and the others still load.
Future<void> termLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    _termRegisteredFamily(family): [
      for (final file in files)
        _termFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$_termFontPackage/assets/fonts/$file.ttf',
    ],
});
