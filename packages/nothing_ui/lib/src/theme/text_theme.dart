import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';
import 'shape.dart';

/// The package that bundles the four typefaces.
const String nothingFontPackage = 'nothing_ui';

/// Geist's family name.
const String nothingFontFamily = 'Geist';

/// Geist Mono's family name.
const String nothingCodeFontFamily = 'Geist Mono';

/// The family name of the typeface pages are named in.
const String nothingTitleFontFamily = 'Page Slab';

/// The family name of the typeface made of dots.
const String nothingFigureFontFamily = 'Figure Dots';

/// Loads the typefaces Nothing bundles into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` doesn't, and draws text in its test font until a test loads
/// them:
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

/// What pages are named in.
///
/// {@category Theme}
enum NothingTitles {
  /// A narrow typeface with slab serifs.
  slab,

  /// The typeface of all other words.
  plain,
}

/// What large figures are set in.
///
/// {@category Theme}
enum NothingFigures {
  /// Dots.
  dots,

  /// The typeface of all other words.
  plain,
}

/// Nothing's type: Geist for every word, a slab serif for the name of a page,
/// dots for large figures and Geist Mono for a running clock.
///
/// The sizes are a phone's; [compact] gives a desktop's.
///
/// {@category Theme}
@immutable
class NothingTextTheme with Diagnosticable {
  /// Every style given.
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
    this.density = NothingDensity.comfortable,
  });

  /// Geist, bundled.
  static const RawTypeface geist = RawTypeface(
    family: nothingFontFamily,
    package: nothingFontPackage,
    capHeight: 0.71,
  );

  /// Geist Mono, bundled: a fixed-width face for code and clocks.
  static const RawTypeface geistMono = RawTypeface(
    family: nothingCodeFontFamily,
    package: nothingFontPackage,
    capHeight: 0.71,
  );

  /// The slab serif pages are named in, bundled.
  static const RawTypeface pageSlab = RawTypeface(
    family: nothingTitleFontFamily,
    package: nothingFontPackage,
    capHeight: 0.75,
  );

  /// The typeface made of dots, bundled.
  static const RawTypeface figureDots = RawTypeface(
    family: nothingFigureFontFamily,
    package: nothingFontPackage,
    capHeight: 0.7,
  );

  /// The type in [colors]' inks, its words set in [typeface] (Geist when
  /// null).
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

  /// The face the words are set in.
  final RawTypeface typeface;

  /// Whose sizes these are: [compact] gives a desktop's.
  final NothingDensity density;

  /// A figure shown large: hours in a week, a day of the month.
  final TextStyle figure;

  /// A clock that runs.
  final TextStyle clock;

  /// The name of a page over it, which shrinks into the bar as it scrolls.
  final TextStyle display;

  /// A longer name, over a page of its own.
  final TextStyle headline;

  /// A dialog's title.
  final TextStyle title;

  /// A sheet's title.
  final TextStyle heading;

  /// Words in a row, a field, a menu.
  final TextStyle body;

  /// Longer text.
  final TextStyle reading;

  /// A second line, a field's name, a hint.
  final TextStyle secondary;

  /// The words of a control.
  final TextStyle label;

  /// The smallest words: under a chart, beside a badge.
  final TextStyle caption;

  /// A short name in capitals over a figure.
  final TextStyle caps;

  /// [style] at another [size]: its letters and words stand as close as they did
  /// for their size, which `copyWith(fontSize: …)` would leave as they were.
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

  /// These styles for a desktop, each smaller by its own share: the words of
  /// a row 15, the name of a page 34.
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

  /// A copy with the styles given changed.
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

  /// Between [a] and [b].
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
