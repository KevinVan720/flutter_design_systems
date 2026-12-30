/// Text styles and fonts.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'components/content.dart' show ExpressiveTextRole;
import 'fonts.dart';
import 'internal/tokens/keys.g.dart';

export 'internal/tokens/keys.g.dart' show ExpressiveTypeKey;
import 'internal/tokens/token_types.g.dart';
import 'internal/tokens/typography_tokens.g.dart';
import 'internal/type/language_height.g.dart';

/// How tall the letters of a language are. The text styles are the same for all
/// of them.
enum ExpressiveLanguageHeight {
  /// Latin, Greek, Cyrillic and others like them.
  englishLike,

  /// Chinese, Japanese and Korean.
  dense,

  /// Taller ones, such as Arabic, Hebrew, Hindi, Thai and Vietnamese.
  tall;

  /// The height for the language of [locale].
  static ExpressiveLanguageHeight of(Locale locale) {
    final language = locale.languageCode;
    if (ExpressiveLanguageHeightTokens.denseLanguages.contains(language)) {
      return dense;
    }
    if (ExpressiveLanguageHeightTokens.tallLanguages.contains(language)) {
      return tall;
    }
    return englishLike;
  }

  /// The line height for [token], which is the same for all.
  double lineHeight(ExpressiveSp token) => token;
}

/// The text styles: five roles in three sizes, each also in an emphasized form.
///
/// For a font of your own set [display] and [text]. Roboto Flex has Latin,
/// Greek and Cyrillic letters; give a font for other scripts as its `fallback`.
///
/// ```dart
/// final type = const ExpressiveTextTheme().copyWith(
///   text: const RawTypeface(family: 'Inter'),
/// );
/// const world = ExpressiveTextTheme(
///   text: RawTypeface(
///     family: ExpressiveTextTheme.family,
///     fallback: ['NotoSansJP', 'NotoSansArabic'],
///     capHeight: 0.711,
///   ),
/// );
/// ```
@immutable
class ExpressiveTextTheme with Diagnosticable {
  /// Text styles in Roboto Flex, or in fonts of your own.
  const ExpressiveTextTheme({
    this.languageHeight = ExpressiveLanguageHeight.englishLike,
    this.display = robotoFlex,
    this.text = robotoFlex,
    this.overrides = const <ExpressiveTextRole, TextStyle>{},
  });

  /// The font of the display and headline styles.
  ///
  /// Its `fallback` is for letters it doesn't have, and its `capHeight` keeps
  /// labels in the middle of their buttons.
  ///
  /// ```dart
  /// const ExpressiveTextTheme(display: ExpressiveTextTheme.jost, text: RawTypeface(family: 'Inter', package: 'brand_fonts'))
  /// ```
  final RawTypeface display;

  /// The font of the title, body and label styles.
  ///
  /// On the web, a font for other scripts is used only when it is a `fallback`
  /// here.
  final RawTypeface text;

  /// Changes to a role, for all its sizes, such as a heavier weight or more
  /// space between the letters.
  final Map<ExpressiveTextRole, TextStyle> overrides;

  /// A copy with some of the values replaced.
  ExpressiveTextTheme copyWith({
    ExpressiveLanguageHeight? languageHeight,
    RawTypeface? display,
    RawTypeface? text,
    Map<ExpressiveTextRole, TextStyle>? overrides,
  }) => ExpressiveTextTheme(
    languageHeight: languageHeight ?? this.languageHeight,
    display: display ?? this.display,
    text: text ?? this.text,
    overrides: overrides ?? this.overrides,
  );

  /// The name of the font Roboto Flex.
  static const String family = 'RobotoFlex';

  /// Roboto Flex, the usual font. The package has it.
  static const RawTypeface robotoFlex = RawTypeface(
    family: family,
    package: expressiveFontPackage,
    capHeight: 0.711,
  );

  /// Jost, a geometric font. The package has it too.
  static const RawTypeface jost = RawTypeface(
    family: 'Jost',
    package: expressiveFontPackage,
    capHeight: 0.711,
  );

  /// The fonts in the package.
  static const Set<String> _bundled = <String>{family, 'Jost'};

  /// [typeface], with this package named when the font is in it.
  static RawTypeface _resolved(RawTypeface typeface) =>
      typeface.package == null && _bundled.contains(typeface.family)
      ? RawTypeface(
          family: typeface.family,
          package: expressiveFontPackage,
          fallback: typeface.fallback,
          capHeight: typeface.capHeight,
        )
      : typeface;

  /// The fonts in use, for a `RawTypefaceScope`.
  List<RawTypeface> get typefaces {
    final shown = _resolved(display);
    final body = _resolved(text);
    return shown == body ? [shown] : [shown, body];
  }

  /// How tall the letters are.
  final ExpressiveLanguageHeight languageHeight;

  /// The styles for the language of [locale].
  ExpressiveTextTheme forLocale(Locale locale) =>
      copyWith(languageHeight: ExpressiveLanguageHeight.of(locale));

  /// The style for [key].
  TextStyle of(ExpressiveTypeKey key) =>
      (_styles[this] ??= <ExpressiveTypeKey, TextStyle>{}).putIfAbsent(
        key,
        () => _build(key),
      );

  // Animation frames must not be kept alive by a process-wide value-keyed cache.
  static final _styles = Expando<Map<ExpressiveTypeKey, TextStyle>>();

  /// [a] in the first half and [b] in the second.
  static ExpressiveTextTheme lerp(
    ExpressiveTextTheme a,
    ExpressiveTextTheme b,
    double t,
  ) => t < .5 ? a : b;

  TextStyle _build(ExpressiveTypeKey key) {
    final token = ExpressiveTypographyTokens.of(key);
    final double size = token.fontSize;
    final isDisplay =
        key.name.startsWith('display') || key.name.startsWith('headline');
    final weight = token.fontWeight;
    final face = _resolved(isDisplay ? display : text);
    final base = TextStyle(
      // The typeface under the name its package registers it by, rather than
      // through `package`, which would prefix the fallback families too:
      // those are the app's own.
      fontFamily: face.fontFamily,
      fontFamilyFallback: rawWithKeySigns(
        face.fallback.isEmpty ? null : face.fallback,
      ),
      fontSize: size,
      fontWeight: weight,
      letterSpacing: token.letterSpacing,
      height: languageHeight.lineHeight(token.lineHeight) / token.fontSize,
      leadingDistribution: TextLeadingDistribution.even,
      fontVariations: <FontVariation>[
        FontVariation.weight(weight.value.toDouble()),
        FontVariation.opticalSize(size),
      ],
    );
    final over = overrides.isEmpty
        ? null
        : overrides[ExpressiveTextRole.values.firstWhere(
            (role) => key.name.startsWith(role.name),
          )];
    if (over == null) return base;
    final merged = base.merge(over);
    if (over.fontVariations != null) return merged;
    return merged.copyWith(
      fontVariations: <FontVariation>[
        FontVariation.weight((over.fontWeight ?? weight).value.toDouble()),
        FontVariation.opticalSize(merged.fontSize ?? size),
      ],
    );
  }

  /// The largest text, for a few large letters.
  TextStyle get displayLarge => of(ExpressiveTypeKey.displayLarge);

  /// A step smaller than [displayLarge].
  TextStyle get displayMedium => of(ExpressiveTypeKey.displayMedium);

  /// A step smaller than [displayMedium].
  TextStyle get displaySmall => of(ExpressiveTypeKey.displaySmall);

  /// A large headline.
  TextStyle get headlineLarge => of(ExpressiveTypeKey.headlineLarge);

  /// A headline.
  TextStyle get headlineMedium => of(ExpressiveTypeKey.headlineMedium);

  /// A small headline.
  TextStyle get headlineSmall => of(ExpressiveTypeKey.headlineSmall);

  /// A large title, such as in an app bar.
  TextStyle get titleLarge => of(ExpressiveTypeKey.titleLarge);

  /// A title.
  TextStyle get titleMedium => of(ExpressiveTypeKey.titleMedium);

  /// A small title.
  TextStyle get titleSmall => of(ExpressiveTypeKey.titleSmall);

  /// Large text to read.
  TextStyle get bodyLarge => of(ExpressiveTypeKey.bodyLarge);

  /// The usual text to read.
  TextStyle get bodyMedium => of(ExpressiveTypeKey.bodyMedium);

  /// Small text to read.
  TextStyle get bodySmall => of(ExpressiveTypeKey.bodySmall);

  /// A large label, such as on a button.
  TextStyle get labelLarge => of(ExpressiveTypeKey.labelLarge);

  /// A label.
  TextStyle get labelMedium => of(ExpressiveTypeKey.labelMedium);

  /// A small label.
  TextStyle get labelSmall => of(ExpressiveTypeKey.labelSmall);

  /// [displayLarge], emphasized.
  TextStyle get displayLargeEmphasized =>
      of(ExpressiveTypeKey.displayLargeEmphasized);

  /// [displayMedium], emphasized.
  TextStyle get displayMediumEmphasized =>
      of(ExpressiveTypeKey.displayMediumEmphasized);

  /// [displaySmall], emphasized.
  TextStyle get displaySmallEmphasized =>
      of(ExpressiveTypeKey.displaySmallEmphasized);

  /// [headlineLarge], emphasized.
  TextStyle get headlineLargeEmphasized =>
      of(ExpressiveTypeKey.headlineLargeEmphasized);

  /// [headlineMedium], emphasized.
  TextStyle get headlineMediumEmphasized =>
      of(ExpressiveTypeKey.headlineMediumEmphasized);

  /// [headlineSmall], emphasized.
  TextStyle get headlineSmallEmphasized =>
      of(ExpressiveTypeKey.headlineSmallEmphasized);

  /// [titleLarge], emphasized.
  TextStyle get titleLargeEmphasized =>
      of(ExpressiveTypeKey.titleLargeEmphasized);

  /// [titleMedium], emphasized.
  TextStyle get titleMediumEmphasized =>
      of(ExpressiveTypeKey.titleMediumEmphasized);

  /// [titleSmall], emphasized.
  TextStyle get titleSmallEmphasized =>
      of(ExpressiveTypeKey.titleSmallEmphasized);

  /// [bodyLarge], emphasized.
  TextStyle get bodyLargeEmphasized =>
      of(ExpressiveTypeKey.bodyLargeEmphasized);

  /// [bodyMedium], emphasized.
  TextStyle get bodyMediumEmphasized =>
      of(ExpressiveTypeKey.bodyMediumEmphasized);

  /// [bodySmall], emphasized.
  TextStyle get bodySmallEmphasized =>
      of(ExpressiveTypeKey.bodySmallEmphasized);

  /// [labelLarge], emphasized.
  TextStyle get labelLargeEmphasized =>
      of(ExpressiveTypeKey.labelLargeEmphasized);

  /// [labelMedium], emphasized.
  TextStyle get labelMediumEmphasized =>
      of(ExpressiveTypeKey.labelMediumEmphasized);

  /// [labelSmall], emphasized.
  TextStyle get labelSmallEmphasized =>
      of(ExpressiveTypeKey.labelSmallEmphasized);

  @override
  bool operator ==(Object other) =>
      other is ExpressiveTextTheme &&
      other.languageHeight == languageHeight &&
      other.display == display &&
      other.text == text &&
      mapEquals(other.overrides, overrides);

  @override
  int get hashCode => Object.hash(
    languageHeight,
    display,
    text,
    Object.hashAllUnordered(
      overrides.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'display',
          display,
          defaultValue: robotoFlex,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'text',
          text,
          defaultValue: robotoFlex,
        ),
      )
      ..add(
        EnumProperty<ExpressiveLanguageHeight>(
          'languageHeight',
          languageHeight,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<ExpressiveTextRole, TextStyle>>(
          'overrides',
          overrides,
          defaultValue: const <ExpressiveTextRole, TextStyle>{},
        ),
      );
  }
}
