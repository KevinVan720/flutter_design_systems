import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

/// The package that bundles Figtree.
const String oneFontPackage = 'one_design_ui';

/// Figtree' family name.
const String oneFontFamily = 'Figtree';

/// The typeface of code, bundled too.
const String oneCodeFontFamily = 'Geist Mono';

/// Loads Figtree, the typeface One UI bundles, into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` doesn't, and draws text in its test font until a test loads
/// them:
///
/// ```dart
/// setUpAll(oneLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> oneLoadFonts() => rawLoadFonts({
  'packages/$oneFontPackage/$oneFontFamily': [
    'packages/$oneFontPackage/assets/fonts/Figtree.ttf',
  ],
  'packages/$oneFontPackage/$oneCodeFontFamily': [
    'packages/$oneFontPackage/assets/fonts/GeistMono.ttf',
  ],
});

/// One UI's type: Figtree, regular in rows and in what is read, semibold in
/// names, buttons and figures.
///
/// {@category Theme}
@immutable
class OneTextTheme with Diagnosticable {
  /// Every style given.
  const OneTextTheme({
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
    this.typeface = figtree,
  });

  /// Figtree, bundled: its capitals 0.7 of its size.
  static const RawTypeface figtree = RawTypeface(
    family: oneFontFamily,
    package: oneFontPackage,
    capHeight: 0.7,
  );

  /// The type in [colors]' inks, set in [typeface] (Figtree when null).
  factory OneTextTheme.from(OneColors colors, {RawTypeface? typeface}) {
    final type = typeface ?? figtree;
    final own = type == figtree;
    TextStyle face(
      double size,
      double line, {
      double weight = 400,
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
    return OneTextTheme(
      typeface: type,
      display: face(
        40,
        48,
        weight: 600,
        tracking: -0.02,
        features: const [FontFeature.tabularFigures()],
      ),
      largeTitle: face(31.5, 40, weight: 600, tracking: -0.018),
      headline: face(21.6, 28, weight: 700, tracking: -0.018),
      title: face(17.8, 23, weight: 600, tracking: -0.012),
      heading: face(
        13.6,
        18,
        weight: 600,
        tracking: -0.005,
        color: colors.inkMuted,
      ),
      body: face(17.8, 24, tracking: -0.012),
      bodyStrong: face(17.8, 24, weight: 600, tracking: -0.012),
      reading: face(15.2, 23, tracking: -0.012),
      secondary: face(13.1, 17, color: colors.inkMuted),
      label: face(15.2, 20, weight: 600, tracking: -0.012),
      control: face(14, 18, weight: 500, tracking: -0.012),
      caption: face(12, 14, weight: 500),
    );
  }

  /// The face every style is set in.
  final RawTypeface typeface;

  /// A figure shown large: a running clock.
  final TextStyle display;

  /// A page's name in the empty part over the page.
  final TextStyle largeTitle;

  /// A page's name in its bar.
  final TextStyle headline;

  /// A dialog's title, a sheet's, a card's.
  final TextStyle title;

  /// The name over a group of rows.
  final TextStyle heading;

  /// A row's first line, words in a field and on a card.
  final TextStyle body;

  /// The same where it stands out: what is chosen, a button of words.
  final TextStyle bodyStrong;

  /// Longer text: what a dialog says, a note.
  final TextStyle reading;

  /// A second line, a value, a field's name.
  final TextStyle secondary;

  /// The words of a button.
  final TextStyle label;

  /// The words of a chip or a small button.
  final TextStyle control;

  /// The smallest words: under an icon in a bar.
  final TextStyle caption;

  /// These styles with each one's colour changed by [ink].
  OneTextTheme recolored(Color? Function(Color? color) ink) {
    TextStyle of(TextStyle style) => style.copyWith(color: ink(style.color));
    return OneTextTheme(
      typeface: typeface,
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
  OneTextTheme copyWith({
    RawTypeface? typeface,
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
  }) => OneTextTheme(
    typeface: typeface ?? this.typeface,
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
  static OneTextTheme lerp(OneTextTheme a, OneTextTheme b, double t) {
    if (identical(a, b) || a == b) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return OneTextTheme(
      typeface: t < 0.5 ? a.typeface : b.typeface,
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
      other is OneTextTheme &&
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
