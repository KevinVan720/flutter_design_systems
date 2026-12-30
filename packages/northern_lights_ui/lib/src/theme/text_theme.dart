import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

/// The package that has the fonts.
const String auroraFontPackage = 'northern_lights_ui';

/// The name of the font Albert Sans.
const String auroraFontFamily = 'Albert Sans';

/// The name of the font Geist Mono.
const String auroraCodeFontFamily = 'Geist Mono';

/// Loads the fonts Albert Sans and Geist Mono in a widget test. An app doesn't
/// need it.
///
/// ```dart
/// setUpAll(auroraLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> auroraLoadFonts() => rawLoadFonts({
  'packages/$auroraFontPackage/$auroraFontFamily': [
    'packages/$auroraFontPackage/assets/fonts/AlbertSans.ttf',
  ],
  'packages/$auroraFontPackage/$auroraCodeFontFamily': [
    'packages/$auroraFontPackage/assets/fonts/GeistMono.ttf',
  ],
});

/// The text styles of Northern Lights, in Albert Sans.
///
/// {@category Theme}
@immutable
class AuroraTextTheme with Diagnosticable {
  /// All text styles.
  const AuroraTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.reading,
    required this.secondary,
    required this.label,
    required this.caption,
    this.typeface = albertSans,
  });

  /// Albert Sans, which comes with the package.
  static const RawTypeface albertSans = RawTypeface(
    family: auroraFontFamily,
    package: auroraFontPackage,
    capHeight: 0.7,
  );

  /// Geist Mono, a font for code, which comes with the package. It has only
  /// Latin letters.
  static const RawTypeface geistMono = RawTypeface(
    family: auroraCodeFontFamily,
    package: auroraFontPackage,
    capHeight: 0.71,
  );

  /// The text styles in [colors] and [typeface]; null takes Albert Sans.
  factory AuroraTextTheme.from(AuroraColors colors, {RawTypeface? typeface}) {
    final type = typeface ?? albertSans;
    final own = type == albertSans;
    TextStyle face(
      double size,
      double line, {
      double weight = 430,
      double tracking = 0,
      Color? color,
      List<FontFeature>? features,
    }) => TextStyle(
      inherit: false,
      // The registered name and no package, which a style laid over this one
      // would take for its own family too.
      fontFamily: type.fontFamily,
      fontFamilyFallback: rawWithKeySigns(type.fallback),
      fontSize: size,
      height: line / size,
      fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
      fontVariations: own ? [FontVariation.weight(weight)] : null,
      letterSpacing: tracking * size,
      color: color ?? colors.ink,
      fontFeatures: features,
      textBaseline: TextBaseline.alphabetic,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
    return AuroraTextTheme(
      typeface: type,
      display: face(
        84,
        76,
        weight: 350,
        features: const [FontFeature.tabularFigures()],
      ),
      headline: face(25, 32, weight: 500, tracking: -0.02),
      title: face(18, 26, weight: 500, tracking: -0.014),
      heading: face(15, 20, weight: 500, tracking: -0.006),
      body: face(14, 20),
      bodyStrong: face(14, 20, weight: 500, tracking: -0.006),
      reading: face(15, 24),
      secondary: face(13, 18, color: colors.inkMuted),
      label: face(14, 20, weight: 500),
      caption: face(12, 16, color: colors.inkMuted),
    );
  }

  /// The font of all styles.
  final RawTypeface typeface;

  /// A large number, such as that of a timer.
  final TextStyle display;

  /// The title of a page.
  final TextStyle headline;

  /// The title of a dialog or a large panel.
  final TextStyle title;

  /// The title of a section.
  final TextStyle heading;

  /// Text in a row, a field or a list.
  final TextStyle body;

  /// The first line of a row.
  final TextStyle bodyStrong;

  /// Longer text.
  final TextStyle reading;

  /// A second line, the label of a field or a hint.
  final TextStyle secondary;

  /// The label of a control.
  final TextStyle label;

  /// The smallest text, as in a navigation bar or a chart.
  final TextStyle caption;

  List<TextStyle> get _all => [
    display,
    headline,
    title,
    heading,
    body,
    bodyStrong,
    reading,
    secondary,
    label,
    caption,
  ];

  /// Between [a] and [b] at [t].
  static AuroraTextTheme lerp(AuroraTextTheme a, AuroraTextTheme b, double t) {
    if (identical(a, b) || a == b) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return AuroraTextTheme(
      typeface: t < 0.5 ? a.typeface : b.typeface,
      display: s(a.display, b.display),
      headline: s(a.headline, b.headline),
      title: s(a.title, b.title),
      heading: s(a.heading, b.heading),
      body: s(a.body, b.body),
      bodyStrong: s(a.bodyStrong, b.bodyStrong),
      reading: s(a.reading, b.reading),
      secondary: s(a.secondary, b.secondary),
      label: s(a.label, b.label),
      caption: s(a.caption, b.caption),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AuroraTextTheme &&
      other.typeface == typeface &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(typeface, Object.hashAll(_all));
}
