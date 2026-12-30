import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// Streamline's typeface, Jost, which comes with the package.
const String streamlineFontFamily = 'Jost';

/// The typeface of code, Courier Prime, monospaced and in one weight. It comes
/// with the package, for Latin letters only.
const String streamlineCodeFontFamily = 'Courier Prime';

/// The package the typefaces come from.
const String streamlineFontPackage = 'streamline_ui';

/// The typeface for letters that Jost doesn't have: Noto Kufi Arabic, for
/// Arabic, Persian and Urdu. It comes with the package.
///
/// Its lines are as tall as Jost's. In a style of your own, name it with
/// [streamlineFontPackage]:
///
/// ```dart
/// const TextStyle(
///   fontFamily: streamlineFontFamily,
///   fontFamilyFallback: streamlineFontFamilyFallback,
///   package: streamlineFontPackage,
/// )
/// ```
///
/// {@category Theme}
const List<String> streamlineFontFamilyFallback = ['Noto Kufi Arabic'];

// Scripts Jost does not draw and that take no tracking: joined scripts break
// under letter spacing, and CJK, Thai and the Indic scripts need none.
final RegExp _untracked = RegExp(
  '[Ͱ-Ͽ֐-׿؀-ۿݐ-ݿࢠ-ࣿ'
  'ऀ-෿฀-๿ᄀ-ᇿἀ-῿　-鿿'
  '가-힯豈-﫿יִ-﷿ﹰ-﻿]',
);

// Scripts whose platform fonts render heavier than Jost at the same weight
// (Arabic is drawn in the bundled Kufi, to Jost's weights).
final RegExp _heavyFallback = RegExp(
  '[ऀ-෿฀-๿ᄀ-ᇿ　-鿿'
  '가-힯豈-﫿]',
);

/// [style] for the script of [text]: without letter spacing where Jost doesn't
/// have the letters, and a little lighter where the platform's own typeface for
/// them is heavier than Jost.
TextStyle streamlineScriptStyle(TextStyle style, String text) {
  if (!_untracked.hasMatch(text)) return style;
  final weight = style.fontWeight;
  final lighter =
      weight != null && weight.value >= 600 && _heavyFallback.hasMatch(text);
  return style.copyWith(
    letterSpacing: 0,
    fontWeight: lighter
        ? FontWeight.lerp(weight, FontWeight.w400, 1 / 3)
        : weight,
  );
}

/// Loads Streamline's typefaces, so that no text is first drawn in another one.
/// Await it before `runApp`, or call it once in a test:
///
/// ```dart
/// setUpAll(streamlineLoadFonts);
/// ```
///
/// It never fails: a typeface that can't be loaded is reported to
/// [FlutterError.onError], and its text uses the platform's.
///
/// {@category Theme}
Future<void> streamlineLoadFonts() => rawLoadFonts({
  'packages/$streamlineFontPackage/$streamlineCodeFontFamily': [
    'packages/$streamlineFontPackage/assets/fonts/CourierPrime-Regular.ttf',
  ],
  for (final (family, file) in const [
    (streamlineFontFamily, 'Jost'),
    ('Noto Kufi Arabic', 'NotoKufiArabic'),
  ])
    'packages/$streamlineFontPackage/$family': [
      for (final weight in const [400, 500, 600])
        'packages/$streamlineFontPackage/assets/fonts/$file-$weight.ttf',
    ],
});
