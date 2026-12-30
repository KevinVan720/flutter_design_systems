import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package with Pixel's typefaces; null when the app has them itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? pixelFontPackage = 'pixel_art_ui';

/// [family] as Flutter registers it: `packages/pixel_art_ui/Pixel Art 10` from
/// the package. A test that loads the font itself uses this name.
String pixelRegisteredFamily(
  String family, {
  String? package = pixelFontPackage,
}) => package == null ? family : 'packages/$package/$family';

/// One of Pixel's two typefaces, with its measures in font pixels: the squares
/// its letters are made of.
///
/// {@category Text}
@immutable
class PixelFace {
  /// A typeface with these measures.
  const PixelFace({
    required this.family,
    required this.em,
    required this.cap,
    required this.ascent,
    required this.descent,
    required this.line,
    required this.tightLine,
    required this.unifont,
  });

  /// The typeface for body text and labels, 10 font pixels in size.
  static const PixelFace ten = PixelFace(
    family: 'Pixel Art 10',
    em: 10,
    cap: 7,
    ascent: 11,
    descent: 3,
    line: 14,
    tightLine: 12,
    unifont: 'Pixel Art Unifont 10',
  );

  /// The typeface for titles, 12 font pixels in size.
  static const PixelFace twelve = PixelFace(
    family: 'Pixel Art 12',
    em: 12,
    cap: 9,
    ascent: 13,
    descent: 3,
    line: 16,
    tightLine: 14,
    unifont: 'Pixel Art Unifont 12',
  );

  /// Both typefaces, the smaller one first.
  static const List<PixelFace> values = [ten, twelve];

  /// The name of the family.
  final String family;

  /// The font size.
  final int em;

  /// The height of a capital letter.
  final int cap;

  /// The height above the baseline.
  final int ascent;

  /// The depth below the baseline.
  final int descent;

  /// The line height.
  final int line;

  /// The line height of a label on one line.
  final int tightLine;

  /// The font for letters it doesn't have, such as Hebrew, Arabic and Thai.
  final String unifont;

  /// The typeface that Flutter knows as [family]; null when it isn't one of
  /// Pixel's.
  static PixelFace? ofFamily(String? family) {
    if (family == null) return null;
    for (final face in values) {
      if (family == face.family ||
          family == pixelRegisteredFamily(face.family)) {
        return face;
      }
    }
    return null;
  }

  /// The fonts for letters it doesn't have: [unifont], with Hebrew, Arabic and
  /// Thai.
  ///
  /// For Chinese, Japanese or Korean, give a font of your own to
  /// [PixelTextTheme.apply].
  List<String> get fallback => [pixelRegisteredFamily(unifont)];

  @override
  String toString() => 'PixelFace($family)';
}

/// Whether the letters of [locale]'s language are taller than Latin ones, such
/// as Arabic or Thai. Its lines are then higher.
bool pixelTallScript(Locale? locale) => const {
  'ar',
  'fa',
  'ur',
  'ps',
  'he',
  'iw',
  'yi',
  'th',
}.contains(locale?.languageCode);

/// The typeface for code, with Latin letters only.
const String pixelCodeFontFamily = 'Pixel Art Mono 10';

const Map<String, String> _files = {
  pixelCodeFontFamily: 'PixelArtMono10.ttf',
  'Pixel Art 10': 'PixelArt10.ttf',
  'Pixel Art 12': 'PixelArt12.ttf',
  'Pixel Art Unifont 10': 'PixelArtUnifont10.ttf',
  'Pixel Art Unifont 12': 'PixelArtUnifont12.ttf',
};

/// Loads Pixel's typefaces in a widget test, which otherwise draws its test
/// font.
///
/// ```dart
/// setUpAll(pixelLoadFonts);
/// ```
///
/// An app doesn't need it: Flutter loads a package's fonts by itself. A file
/// that can't be loaded is reported, and the others still load.
Future<void> pixelLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: file) in _files.entries)
    pixelRegisteredFamily(family): [
      pixelFontPackage == null
          ? 'assets/fonts/$file'
          : 'packages/$pixelFontPackage/assets/fonts/$file',
    ],
});
