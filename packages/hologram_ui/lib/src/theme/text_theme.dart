import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

/// The package that contains the font Sora.
const String hologramFontPackage = 'hologram_ui';

/// The name of the font Sora.
const String hologramFontFamily = 'Sora';

/// The font for code, Azeret Mono, in one weight and with Latin letters. A
/// browser has no monospaced font of its own to offer.
const String hologramCodeFontFamily = 'Azeret Mono';

/// Loads Hologram's fonts and the Lucide icons ([HologramThemeData.lucide]).
///
/// An app doesn't need it, as Flutter loads the fonts of a package when it
/// starts. Tests need it, as `flutter_test` uses a test font otherwise, and so
/// does an app that leaves the fonts out of its manifest to load them later.
///
/// ```dart
/// setUpAll(hologramLoadFonts);
/// ```
///
/// A font that can't be loaded is reported, and the others still load.
Future<void> hologramLoadFonts() => rawLoadFonts({
  'packages/$hologramFontPackage/$hologramFontFamily': [
    'packages/$hologramFontPackage/assets/fonts/Sora.ttf',
  ],
  'packages/$hologramFontPackage/$hologramCodeFontFamily': [
    'packages/$hologramFontPackage/assets/fonts/AzeretMono-Regular.ttf',
  ],
  // The family Lucide's icons name, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});

/// The old name of [hologramLoadFonts]. `dart fix --apply` renames it.
@Deprecated('Use hologramLoadFonts. This was deprecated in hologram_ui 5.0.0.')
Future<void> loadHologramFonts() => hologramLoadFonts();

/// Hologram's text styles, in Sora. Text has no scan lines, glow or flicker,
/// with any effects.
///
/// ```dart
/// Text('Today', style: HologramTheme.of(context).textTheme.title)
/// ```
///
/// {@category Text}
@immutable
class HologramTextTheme with Diagnosticable {
  /// The text styles, each given.
  const HologramTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.secondary,
    required this.label,
    required this.labelSmall,
    required this.caption,
    required this.figure,
    this.typeface = sora,
  });

  /// Sora, which comes with the package.
  static const RawTypeface sora = RawTypeface(
    family: hologramFontFamily,
    package: hologramFontPackage,
    capHeight: 0.73,
  );

  /// Hologram's text styles in the colours of [colors], and in [typeface]
  /// instead of Sora when it is given.
  ///
  /// Give your font's `capHeight`, so that labels are centred by their
  /// capitals.
  factory HologramTextTheme.from(
    HologramColors colors, {
    RawTypeface? typeface,
  }) {
    final type = typeface ?? sora;
    final own = type == sora;
    // The family and its fallbacks as Flutter registers them, and no `package:`
    // on the styles: a style keeps its package under another (TextStyle.merge),
    // which would put it before an app's own family.
    final names = TextStyle(
      fontFamily: type.family,
      package: type.package,
      fontFamilyFallback: type.fallback,
    );
    TextStyle face(
      double size,
      double line, {
      FontWeight weight = FontWeight.w400,
      double tracking = 0,
      Color? color,
      List<FontFeature>? features,
    }) => TextStyle(
      inherit: false,
      fontFamily: names.fontFamily,
      fontFamilyFallback: rawWithKeySigns(names.fontFamilyFallback),
      fontSize: size,
      height: line / size,
      fontWeight: weight,
      fontVariations: own
          ? [FontVariation.weight(weight.value.toDouble())]
          : null,
      letterSpacing: tracking * size,
      color: color ?? colors.ink,
      fontFeatures: features,
      textBaseline: TextBaseline.alphabetic,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
    const figures = [FontFeature.tabularFigures()];
    return HologramTextTheme(
      typeface: type,
      display: face(34, 42, weight: FontWeight.w300, tracking: -0.02),
      headline: face(26, 34, weight: FontWeight.w300, tracking: -0.015),
      title: face(20, 28, weight: FontWeight.w500, tracking: -0.01),
      heading: face(16, 22, weight: FontWeight.w600),
      body: face(15, 22),
      bodyStrong: face(15, 22, weight: FontWeight.w600),
      secondary: face(13.5, 19, color: colors.inkMuted),
      label: face(14, 20, weight: FontWeight.w500, tracking: 0.005),
      labelSmall: face(12.5, 16, weight: FontWeight.w500, tracking: 0.01),
      caption: face(12, 16, color: colors.inkMuted, tracking: 0.01),
      figure: face(
        32,
        38,
        weight: FontWeight.w300,
        tracking: -0.02,
        features: figures,
      ),
    );
  }

  /// The font of all styles.
  final RawTypeface typeface;

  /// The largest text, as on a launch screen: 34.
  final TextStyle display;

  /// The title of a page on a large screen: 26.
  final TextStyle headline;

  /// The title of a page, a dialog or a card: 20.
  final TextStyle title;

  /// The heading of a section, or the first line of a row: 16.
  final TextStyle heading;

  /// Text to read: 15.
  final TextStyle body;

  /// Text to read, in semibold: 15.
  final TextStyle bodyStrong;

  /// The second line of a row, or a description: 13.5.
  final TextStyle secondary;

  /// The label of a button, a tab or a field: 14.
  final TextStyle label;

  /// The label of a chip or a badge: 12.5.
  final TextStyle labelSmall;

  /// A hint, a time or a counter: 12.
  final TextStyle caption;

  /// A large number, as in a statistic, with all digits of equal width: 32.
  final TextStyle figure;

  /// Text styles between [a] and [b].
  static HologramTextTheme lerp(
    HologramTextTheme a,
    HologramTextTheme b,
    double t,
  ) {
    if (identical(a, b)) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return HologramTextTheme(
      typeface: t < 0.5 ? a.typeface : b.typeface,
      display: s(a.display, b.display),
      headline: s(a.headline, b.headline),
      title: s(a.title, b.title),
      heading: s(a.heading, b.heading),
      body: s(a.body, b.body),
      bodyStrong: s(a.bodyStrong, b.bodyStrong),
      secondary: s(a.secondary, b.secondary),
      label: s(a.label, b.label),
      labelSmall: s(a.labelSmall, b.labelSmall),
      caption: s(a.caption, b.caption),
      figure: s(a.figure, b.figure),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HologramTextTheme &&
      other.typeface == typeface &&
      other.display == display &&
      other.headline == headline &&
      other.title == title &&
      other.heading == heading &&
      other.body == body &&
      other.bodyStrong == bodyStrong &&
      other.secondary == secondary &&
      other.label == label &&
      other.labelSmall == labelSmall &&
      other.caption == caption &&
      other.figure == figure;

  @override
  int get hashCode => Object.hash(
    typeface,
    display,
    headline,
    title,
    heading,
    body,
    bodyStrong,
    secondary,
    label,
    labelSmall,
    caption,
    figure,
  );
}
