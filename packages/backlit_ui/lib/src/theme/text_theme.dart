import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

/// The package that bundles Hanken Grotesk.
const String backlitFontPackage = 'backlit_ui';

/// The family name of Hanken Grotesk.
const String backlitFontFamily = 'Hanken Grotesk';

/// Loads the typefaces Backlit bundles, Hanken Grotesk and Overpass Mono for
/// code, into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` doesn't, and draws text in its test font until a test loads
/// them:
///
/// ```dart
/// setUpAll(backlitLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> backlitLoadFonts() => rawLoadFonts({
  'packages/$backlitFontPackage/$backlitFontFamily': [
    'packages/$backlitFontPackage/assets/fonts/HankenGrotesk.ttf',
  ],
  'packages/$backlitFontPackage/Overpass Mono': [
    'packages/$backlitFontPackage/assets/fonts/OverpassMono.ttf',
  ],
});

/// Backlit's type: Hanken Grotesk, large and quiet.
///
/// A figure shown large is light, a title is medium, and nothing is set in
/// capitals: the light is what stands out.
///
/// {@category Theme}
@immutable
class BacklitTextTheme with Diagnosticable {
  /// Every style given.
  const BacklitTextTheme({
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
    this.typeface = hankenGrotesk,
  });

  /// Hanken Grotesk, bundled: its capitals 0.697 of its size.
  static const RawTypeface hankenGrotesk = RawTypeface(
    family: backlitFontFamily,
    package: backlitFontPackage,
    capHeight: 0.697,
  );

  /// The type in [colors]' inks, set in [typeface] (Hanken Grotesk when null).
  factory BacklitTextTheme.from(BacklitColors colors, {RawTypeface? typeface}) {
    final type = typeface ?? hankenGrotesk;
    final own = type == hankenGrotesk;
    TextStyle face(
      double size,
      double line, {
      double weight = 400,
      double tracking = 0,
      Color? color,
      List<FontFeature>? features,
    }) => TextStyle(
      inherit: false,
      // The family as it is registered, and no package: a style that names one
      // passes it on to every family merged into it, so that an app's own font
      // would be looked for in this package.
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
    return BacklitTextTheme(
      typeface: type,
      display: face(
        72,
        72,
        weight: 300,
        tracking: -0.045,
        features: const [FontFeature.tabularFigures()],
      ),
      headline: face(31, 36, weight: 500, tracking: -0.026),
      title: face(20, 27, weight: 500, tracking: -0.018),
      heading: face(17, 23, weight: 500, tracking: -0.012),
      body: face(15, 21),
      bodyStrong: face(15, 21, weight: 500, tracking: -0.012),
      reading: face(16, 25),
      secondary: face(13.5, 19, color: colors.inkMuted),
      label: face(15, 21, weight: 500),
      caption: face(12.5, 17, color: colors.inkMuted),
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
  static BacklitTextTheme lerp(
    BacklitTextTheme a,
    BacklitTextTheme b,
    double t,
  ) {
    if (identical(a, b) || a == b) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return BacklitTextTheme(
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
      other is BacklitTextTheme &&
      other.typeface == typeface &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(typeface, Object.hashAll(_all));
}
