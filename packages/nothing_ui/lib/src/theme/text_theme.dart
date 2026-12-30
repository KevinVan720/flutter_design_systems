import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';
import 'shape.dart';

/// The package with the four fonts.
const String nothingFontPackage = 'nothing_ui';

/// The font Geist.
const String nothingFontFamily = 'Geist';

/// The name of the font Geist Mono.
const String nothingCodeFontFamily = 'Geist Mono';

/// The font for the titles of pages.
const String nothingTitleFontFamily = 'Page Slab';

/// The font made of dots.
const String nothingFigureFontFamily = 'Figure Dots';

/// Loads the fonts in a widget test. An app doesn't need it.
///
/// ```dart
/// setUpAll(nothingLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> nothingLoadFonts() => rawLoadFonts({
  for (final (family, file) in const [
    (nothingFontFamily, 'Geist'),
    (nothingCodeFontFamily, 'GeistMono'),
    (nothingTitleFontFamily, 'PageSlab'),
    (nothingFigureFontFamily, 'FigureDots'),
  ])
    'packages/$nothingFontPackage/$family': [
      'packages/$nothingFontPackage/assets/fonts/$file.ttf',
    ],
});

/// The font for the titles of pages.
///
/// {@category Theme}
enum NothingTitles {
  /// A narrow font with serifs.
  slab,

  /// The same font as other text.
  plain,
}

/// The font for large numbers.
///
/// {@category Theme}
enum NothingFigures {
  /// A font made of dots.
  dots,

  /// The same font as other text.
  plain,
}

/// The text styles of Nothing OS: in Geist, with a font with serifs for the
/// titles of pages and one made of dots for large numbers. The sizes are for a
/// phone; [compact] has those for a desktop.
///
/// {@category Theme}
@immutable
class NothingTextTheme with Diagnosticable {
  /// All text styles.
  const NothingTextTheme({
    required this.figure,
    required this.clock,
    required this.display,
    required this.headline,
    required this.title,
    required this.heading,
    required this.body,
    required this.reading,
    required this.secondary,
    required this.label,
    required this.caption,
    required this.caps,
    this.typeface = geist,
    this.density = NothingDensity.standard,
  });

  /// Geist, which comes with the package.
  static const RawTypeface geist = RawTypeface(
    family: nothingFontFamily,
    package: nothingFontPackage,
    capHeight: 0.71,
  );

  /// Geist Mono, a font for code and clocks, which comes with the package.
  static const RawTypeface geistMono = RawTypeface(
    family: nothingCodeFontFamily,
    package: nothingFontPackage,
    capHeight: 0.71,
  );

  /// The font for the titles of pages, which comes with the package.
  static const RawTypeface pageSlab = RawTypeface(
    family: nothingTitleFontFamily,
    package: nothingFontPackage,
    capHeight: 0.75,
  );

  /// The font made of dots, which comes with the package.
  static const RawTypeface figureDots = RawTypeface(
    family: nothingFigureFontFamily,
    package: nothingFontPackage,
    capHeight: 0.7,
  );

  /// Text styles in the colours of [colors] and in the font [typeface]; null is
  /// Geist.
  factory NothingTextTheme.from(
    NothingColors colors, {
    RawTypeface? typeface,
    NothingTitles titles = NothingTitles.slab,
    NothingFigures figures = NothingFigures.dots,
  }) {
    final type = typeface ?? geist;
    TextStyle face(
      double size,
      double height, {
      RawTypeface? of,
      double weight = 400,
      double tracking = 0,
      double words = 0,
      Color? color,
      List<FontFeature>? features,
    }) {
      final own = of ?? type;
      return TextStyle(
        inherit: false,
        // The registered name and no package, which a style laid over this one
        // would take for its own family too.
        fontFamily: own.fontFamily,
        fontFamilyFallback: rawWithKeySigns(own.fallback),
        fontSize: size,
        height: height,
        fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
        fontVariations: own == geist || own == geistMono
            ? [FontVariation.weight(weight)]
            : null,
        letterSpacing: tracking * size,
        wordSpacing: words * size,
        color: color ?? colors.ink,
        fontFeatures: features,
        textBaseline: TextBaseline.alphabetic,
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      );
    }

    TextStyle name(double size, double height) => titles == NothingTitles.slab
        ? face(size, height, of: pageSlab, tracking: -0.004, words: -0.09)
        : face(size, height, tracking: -0.02);

    return NothingTextTheme(
      typeface: type,
      figure: figures == NothingFigures.dots
          ? face(44, 1, of: figureDots, tracking: -0.055, words: -0.08)
          : face(
              44,
              1,
              weight: 300,
              tracking: -0.03,
              features: const [FontFeature.tabularFigures()],
            ),
      clock: face(
        52,
        1,
        of: geistMono,
        weight: 300,
        tracking: -0.06,
        features: const [FontFeature.slashedZero()],
      ),
      display: name(35.6, 1.15),
      headline: name(28.8, 1.2),
      title: face(19, 1.3),
      heading: face(17.8, 1.3, weight: 500),
      body: face(18, 1.3),
      reading: face(15.4, 1.45),
      secondary: face(14, 1.35, color: colors.inkMuted),
      label: face(14, 1.3, weight: 500),
      caption: face(13, 1.3, color: colors.inkMuted),
      caps: face(
        11,
        1.3,
        of: geistMono,
        tracking: 0.02,
        color: colors.inkMuted,
      ),
    );
  }

  /// The font of the text.
  final RawTypeface typeface;

  /// The density these sizes are for.
  final NothingDensity density;

  /// A large number, such as the hours of a week.
  final TextStyle figure;

  /// A running clock.
  final TextStyle clock;

  /// The large title of a page, which moves into the bar when the page scrolls.
  final TextStyle display;

  /// The title of a page that needs several lines, and the number of a stat
  /// tile.
  final TextStyle headline;

  /// The title of a dialog.
  final TextStyle title;

  /// The title of a sheet.
  final TextStyle heading;

  /// Text in a row, a field or a menu.
  final TextStyle body;

  /// Longer text.
  final TextStyle reading;

  /// A second line, the label of a field or a hint.
  final TextStyle secondary;

  /// The label of a control.
  final TextStyle label;

  /// The smallest text, as below a chart.
  final TextStyle caption;

  /// A short label in capitals above a number, for your own text. No component
  /// uses it.
  final TextStyle caps;

  /// [style] in another [size], with the space between letters and lines that
  /// fits it. `copyWith(fontSize: …)` keeps the old ones.
  ///
  /// ```dart
  /// Text('26', style: NothingTextTheme.sized(type.figure, 60))
  /// ```
  static TextStyle sized(TextStyle style, double size) {
    final share = size / (style.fontSize ?? size);
    return style.copyWith(
      fontSize: size,
      letterSpacing: (style.letterSpacing ?? 0) * share,
      wordSpacing: (style.wordSpacing ?? 0) * share,
    );
  }

  /// These styles in the sizes for a desktop.
  NothingTextTheme get compact {
    if (density == NothingDensity.compact) return this;
    TextStyle s(TextStyle style, double share) =>
        sized(style, style.fontSize! * share);
    return copyWith(
      density: NothingDensity.compact,
      display: s(display, 34 / 35.6),
      headline: s(headline, 32 / 28.8),
      title: s(title, 18 / 19),
      heading: s(heading, 17 / 17.8),
      body: s(body, 15 / 18),
      reading: s(reading, 14.5 / 15.4),
      secondary: s(secondary, 13 / 14),
      label: s(label, 13.5 / 14),
      caption: s(caption, 12.5 / 13),
    );
  }

  /// A copy with the given values replaced.
  NothingTextTheme copyWith({
    RawTypeface? typeface,
    NothingDensity? density,
    TextStyle? figure,
    TextStyle? clock,
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? reading,
    TextStyle? secondary,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? caps,
  }) => NothingTextTheme(
    typeface: typeface ?? this.typeface,
    density: density ?? this.density,
    figure: figure ?? this.figure,
    clock: clock ?? this.clock,
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    reading: reading ?? this.reading,
    secondary: secondary ?? this.secondary,
    label: label ?? this.label,
    caption: caption ?? this.caption,
    caps: caps ?? this.caps,
  );

  /// These styles, each changed by [change].
  NothingTextTheme map(TextStyle Function(TextStyle style) change) =>
      NothingTextTheme(
        typeface: typeface,
        density: density,
        figure: change(figure),
        clock: change(clock),
        display: change(display),
        headline: change(headline),
        title: change(title),
        heading: change(heading),
        body: change(body),
        reading: change(reading),
        secondary: change(secondary),
        label: change(label),
        caption: change(caption),
        caps: change(caps),
      );

  List<TextStyle> get _all => [
    figure,
    clock,
    display,
    headline,
    title,
    heading,
    body,
    reading,
    secondary,
    label,
    caption,
    caps,
  ];

  /// Between [a] and [b] at [t].
  static NothingTextTheme lerp(
    NothingTextTheme a,
    NothingTextTheme b,
    double t,
  ) {
    if (identical(a, b) || a == b) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return NothingTextTheme(
      typeface: t < 0.5 ? a.typeface : b.typeface,
      density: t < 0.5 ? a.density : b.density,
      figure: s(a.figure, b.figure),
      clock: s(a.clock, b.clock),
      display: s(a.display, b.display),
      headline: s(a.headline, b.headline),
      title: s(a.title, b.title),
      heading: s(a.heading, b.heading),
      body: s(a.body, b.body),
      reading: s(a.reading, b.reading),
      secondary: s(a.secondary, b.secondary),
      label: s(a.label, b.label),
      caption: s(a.caption, b.caption),
      caps: s(a.caps, b.caps),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NothingTextTheme &&
      other.typeface == typeface &&
      other.density == density &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(typeface, density, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface))
      ..add(DiagnosticsProperty<TextStyle>('display', display))
      ..add(DiagnosticsProperty<TextStyle>('body', body));
  }
}
