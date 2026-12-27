import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

/// The package that bundles Albert Sans and Geist Mono.
const String auroraFontPackage = 'northern_lights_ui';

/// Albert Sans' family name.
const String auroraFontFamily = 'Albert Sans';

/// Geist Mono's family name.
const String auroraCodeFontFamily = 'Geist Mono';

/// Loads the typefaces Northern Lights bundles, Albert Sans and Geist Mono,
/// into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` doesn't, and draws text in its test font until a test loads
/// them:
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

/// Northern Lights' type: Albert Sans, large and quiet.
///
/// Weights stay between 350 and 600 and nothing is set in capitals: the light
/// is what stands out.
///
/// {@category Theme}
@immutable
class AuroraTextTheme with Diagnosticable {
  /// Every style given.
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

  /// Albert Sans, bundled: its capitals 0.7 of its size.
  static const RawTypeface albertSans = RawTypeface(
    family: auroraFontFamily,
    package: auroraFontPackage,
    capHeight: 0.7,
  );

  /// Geist Mono, bundled: a fixed-width face for code, Latin only.
  static const RawTypeface geistMono = RawTypeface(
    family: auroraCodeFontFamily,
    package: auroraFontPackage,
    capHeight: 0.71,
  );

  /// The type in [colors]' inks, set in [typeface] (Albert Sans when null).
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

  /// The face every style is set in.
  final RawTypeface typeface;

  /// A figure shown large: a running clock.
  final TextStyle display;

  /// A page's name.
  final TextStyle headline;

  /// A dialog's or a large panel's title.
  final TextStyle title;

  /// A section's name.
  final TextStyle heading;

  /// Words in a row, a field, a list.
  final TextStyle body;

  /// A row's first line.
  final TextStyle bodyStrong;

  /// Longer text.
  final TextStyle reading;

  /// A second line, a field's label, a hint.
  final TextStyle secondary;

  /// The words of a control.
  final TextStyle label;

  /// The smallest words: a tab bar's, a chart's.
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

  /// Between [a] and [b].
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
