import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

/// The package that bundles Reddit Sans.
const String hyperFontPackage = 'hyper_design_ui';

/// Reddit Sans' family name.
const String hyperFontFamily = 'Reddit Sans';

/// The typeface of code, bundled too.
const String hyperCodeFontFamily = 'Geist Mono';

/// Loads Reddit Sans, the typeface Hyper bundles, into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` doesn't, and draws text in its test font until a test loads
/// them:
///
/// ```dart
/// setUpAll(hyperLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> hyperLoadFonts() => rawLoadFonts({
  'packages/$hyperFontPackage/$hyperFontFamily': [
    'packages/$hyperFontPackage/assets/fonts/RedditSans.ttf',
  ],
  'packages/$hyperFontPackage/$hyperCodeFontFamily': [
    'packages/$hyperFontPackage/assets/fonts/GeistMono.ttf',
  ],
});

/// Hyper's type: Reddit Sans in two weights, a light one for what is large or
/// long and a firm one for what is read first or pressed.
///
/// {@category Theme}
@immutable
class HyperTextTheme with Diagnosticable {
  /// Every style given.
  const HyperTextTheme({
    required this.figure,
    required this.display,
    required this.largeTitle,
    required this.headline,
    required this.title,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.reading,
    required this.secondary,
    required this.label,
    required this.control,
    required this.caption,
    this.typeface = redditSans,
  });

  /// Reddit Sans, bundled: its capitals 0.7 of its size.
  static const RawTypeface redditSans = RawTypeface(
    family: hyperFontFamily,
    package: hyperFontPackage,
    capHeight: 0.7,
  );

  /// The type in [colors]' inks, set in [typeface] (Reddit Sans when null).
  factory HyperTextTheme.from(HyperColors colors, {RawTypeface? typeface}) {
    final type = typeface ?? redditSans;
    final own = type == redditSans;
    TextStyle face(
      double size,
      double line, {
      double weight = 410,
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
    // What is read first and what is pressed.
    const firm = 620.0;
    return HyperTextTheme(
      typeface: type,
      figure: face(
        92,
        100,
        weight: 250,
        tracking: -0.02,
        features: const [FontFeature.tabularFigures()],
      ),
      display: face(
        46,
        56,
        weight: 400,
        tracking: -0.011,
        features: const [FontFeature.tabularFigures()],
      ),
      largeTitle: face(32, 42, weight: 400, tracking: -0.003),
      headline: face(20, 26, weight: firm),
      title: face(18, 24, weight: firm),
      heading: face(14.3, 19, weight: firm, color: colors.label),
      body: face(17, 22, weight: 430),
      bodyStrong: face(17, 22, weight: firm),
      reading: face(16.3, 22, weight: 440),
      secondary: face(13.8, 18, color: colors.inkMuted),
      label: face(17, 22, weight: firm),
      control: face(14.3, 19, weight: firm),
      caption: face(11.5, 14, weight: firm),
    );
  }

  /// The face every style is set in.
  final RawTypeface typeface;

  /// The one thing a page with a ground of its own is about, very large and
  /// thin: the degrees on a weather page.
  final TextStyle figure;

  /// A figure shown large: a running clock.
  final TextStyle display;

  /// A page's name at the head of the page.
  final TextStyle largeTitle;

  /// A sheet's title, a month's name.
  final TextStyle headline;

  /// A dialog's title, and a page's name in its bar.
  final TextStyle title;

  /// The name over a group of rows.
  final TextStyle heading;

  /// Words in a field and on a card.
  final TextStyle body;

  /// A row's first line.
  final TextStyle bodyStrong;

  /// Longer text: what a dialog says, a menu's lines.
  final TextStyle reading;

  /// A second line, a value, a field's name.
  final TextStyle secondary;

  /// The words of a button.
  final TextStyle label;

  /// The words of a chip, a segment or a small button.
  final TextStyle control;

  /// The smallest words: under an icon in a bar.
  final TextStyle caption;

  /// These styles with each one's colour changed by [ink].
  HyperTextTheme recolored(Color? Function(Color? color) ink) {
    TextStyle of(TextStyle style) => style.copyWith(color: ink(style.color));
    return HyperTextTheme(
      typeface: typeface,
      figure: of(figure),
      display: of(display),
      largeTitle: of(largeTitle),
      headline: of(headline),
      title: of(title),
      heading: of(heading),
      body: of(body),
      bodyStrong: of(bodyStrong),
      reading: of(reading),
      secondary: of(secondary),
      label: of(label),
      control: of(control),
      caption: of(caption),
    );
  }

  /// A copy with the styles given changed.
  HyperTextTheme copyWith({
    RawTypeface? typeface,
    TextStyle? figure,
    TextStyle? display,
    TextStyle? largeTitle,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? reading,
    TextStyle? secondary,
    TextStyle? label,
    TextStyle? control,
    TextStyle? caption,
  }) => HyperTextTheme(
    typeface: typeface ?? this.typeface,
    figure: figure ?? this.figure,
    display: display ?? this.display,
    largeTitle: largeTitle ?? this.largeTitle,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    bodyStrong: bodyStrong ?? this.bodyStrong,
    reading: reading ?? this.reading,
    secondary: secondary ?? this.secondary,
    label: label ?? this.label,
    control: control ?? this.control,
    caption: caption ?? this.caption,
  );

  List<TextStyle> get _all => [
    figure,
    display,
    largeTitle,
    headline,
    title,
    heading,
    body,
    bodyStrong,
    reading,
    secondary,
    label,
    control,
    caption,
  ];

  /// Between [a] and [b].
  static HyperTextTheme lerp(HyperTextTheme a, HyperTextTheme b, double t) {
    if (identical(a, b) || a == b) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return HyperTextTheme(
      typeface: t < 0.5 ? a.typeface : b.typeface,
      figure: s(a.figure, b.figure),
      display: s(a.display, b.display),
      largeTitle: s(a.largeTitle, b.largeTitle),
      headline: s(a.headline, b.headline),
      title: s(a.title, b.title),
      heading: s(a.heading, b.heading),
      body: s(a.body, b.body),
      bodyStrong: s(a.bodyStrong, b.bodyStrong),
      reading: s(a.reading, b.reading),
      secondary: s(a.secondary, b.secondary),
      label: s(a.label, b.label),
      control: s(a.control, b.control),
      caption: s(a.caption, b.caption),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HyperTextTheme &&
      other.typeface == typeface &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(typeface, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RawTypeface>('typeface', typeface));
  }
}
