import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

/// The package with the fonts.
const String oneFontPackage = 'one_design_ui';

/// The name of the font Figtree.
const String oneFontFamily = 'Figtree';

/// The name of the font Geist Mono.
const String oneCodeFontFamily = 'Geist Mono';

/// Loads the fonts in a widget test. An app doesn't need it.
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

/// The text styles of One UI, in the font Figtree.
///
/// {@category Theme}
@immutable
class OneTextTheme with Diagnosticable {
  /// All text styles.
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

  /// Figtree, which comes with the package.
  static const RawTypeface figtree = RawTypeface(
    family: oneFontFamily,
    package: oneFontPackage,
    capHeight: 0.7,
  );

  /// The text styles in the colours of [colors] and in the font [typeface];
  /// null takes Figtree.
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

  /// The font of all styles.
  final RawTypeface typeface;

  /// A large number, such as that of a timer.
  final TextStyle display;

  /// The large title above a page.
  final TextStyle largeTitle;

  /// The title of a page in its bar, and the number of a stat tile or a chart.
  final TextStyle headline;

  /// The title of a dialog, a sheet or a banner.
  final TextStyle title;

  /// The title above a group of rows.
  final TextStyle heading;

  /// The first line of a row, and text in a field and on a card.
  final TextStyle body;

  /// [body] in bold, for what matters more, such as the open destination.
  final TextStyle bodyStrong;

  /// Longer text, as in a dialog or a message.
  final TextStyle reading;

  /// A second line, a value at the end of a row, and the label of a field.
  final TextStyle secondary;

  /// The label of a control.
  final TextStyle label;

  /// The label of a chip or a small button.
  final TextStyle control;

  /// The smallest text, such as below an icon in the navigation bar.
  final TextStyle caption;

  /// These styles, each with its colour changed by [ink].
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

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t].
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
