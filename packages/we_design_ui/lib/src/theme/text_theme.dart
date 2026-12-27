import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

const RawTypeface _dejaVu = RawTypeface(
  family: 'DejaVu Sans Mono',
  package: 'we_design_ui',
  capHeight: 0.729,
);

/// Loads the typeface of code that comes with WeUI into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` doesn't, and draws text in its test font until a test loads
/// them:
///
/// ```dart
/// setUpAll(weLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> weLoadFonts() => rawLoadFonts({
  // In a test it stands in for the systems' own too.
  for (final family in [
    _dejaVu.fontFamily!,
    'monospace',
    'Menlo',
    'Consolas',
    'Liberation Mono',
  ])
    family: const ['packages/we_design_ui/assets/fonts/DejaVuSansMono.ttf'],
});

/// WeUI's type: 17 for almost every word, 14 for what explains it, and medium
/// weight in place of larger sizes.
///
/// It uses the reader's own system typeface, as WeUI does, unless the theme is
/// given another. For code in a browser, which has none to give, it brings
/// DejaVu Sans Mono.
///
/// ```dart
/// Text('Harbour film', style: WeTheme.of(context).textTheme.title)
/// ```
///
/// {@category Theme}
@immutable
class WeTextTheme with Diagnosticable {
  /// Every style given.
  const WeTextTheme({
    required this.figure,
    required this.headline,
    required this.title,
    required this.heading,
    required this.body,
    required this.reading,
    required this.secondary,
    required this.label,
    required this.smallLabel,
    required this.caption,
    required this.micro,
    required this.code,
    this.typeface = systemTypeface,
    this.codeTypeface = systemTypeface,
  });

  /// The typeface of the reader's system.
  static const RawTypeface systemTypeface = RawTypeface();

  /// The type in the tones of [colors].
  factory WeTextTheme.from(
    WeColors colors, {
    RawTypeface typeface = systemTypeface,
    RawTypeface codeTypeface = systemTypeface,
  }) {
    TextStyle face(
      double size,
      double height, {
      FontWeight weight = FontWeight.w400,
      Color? color,
      RawTypeface? of,
      List<FontFeature>? features,
    }) {
      final own = of ?? typeface;
      return TextStyle(
        inherit: false,
        // The registered name and no package, which a style laid over this one
        // would take for its own family too.
        fontFamily: own.fontFamily,
        fontFamilyFallback: rawWithKeySigns(
          own.fallback.isEmpty ? null : own.fallback,
        ),
        fontSize: size,
        height: height,
        fontWeight: weight,
        letterSpacing: 0,
        wordSpacing: 0,
        color: color ?? colors.ink,
        fontFeatures: features,
        textBaseline: TextBaseline.alphabetic,
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      );
    }

    const medium = FontWeight.w500;
    return WeTextTheme(
      typeface: typeface,
      codeTypeface: codeTypeface,
      figure: face(27, 1.2, features: const [FontFeature.tabularFigures()]),
      headline: face(22, 1.36, weight: medium),
      title: face(17, 1.4, weight: medium),
      heading: face(15, 1.4, weight: medium),
      body: face(17, 24 / 17),
      reading: face(17, 1.6),
      secondary: face(14, 1.4, color: colors.inkMuted),
      label: face(17, 24 / 17, weight: medium),
      smallLabel: face(14, 20 / 14, weight: medium),
      caption: face(12, 1.4, color: colors.inkMuted),
      micro: face(10, 1.4, color: colors.inkMuted),
      code: face(14, 1.5, of: codeTypeface),
    );
  }

  /// The face the words are set in.
  final RawTypeface typeface;

  /// The face code is set in.
  final RawTypeface codeTypeface;

  /// A figure shown large, such as a sum: 27.
  final TextStyle figure;

  /// The name of a form or of a result: 22, medium.
  final TextStyle headline;

  /// The name of a page in its bar, a dialog's title: 17, medium.
  final TextStyle title;

  /// The title of a sheet or of a panel: 15, medium.
  final TextStyle heading;

  /// Words in a row, a field, a dialog: 17.
  final TextStyle body;

  /// Longer text: 17, its lines further apart.
  final TextStyle reading;

  /// What explains a row, the name of a group, a hint: 14.
  final TextStyle secondary;

  /// The words of a button: 17, medium.
  final TextStyle label;

  /// The words of a small button: 14, medium.
  final TextStyle smallLabel;

  /// The smallest text: a note at a page's foot, a badge: 12.
  final TextStyle caption;

  /// The name under an icon of the tab bar: 10.
  final TextStyle micro;

  /// Code: 14.
  final TextStyle code;

  /// A copy with the styles given changed.
  WeTextTheme copyWith({
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    TextStyle? figure,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? reading,
    TextStyle? secondary,
    TextStyle? label,
    TextStyle? smallLabel,
    TextStyle? caption,
    TextStyle? micro,
    TextStyle? code,
  }) => WeTextTheme(
    typeface: typeface ?? this.typeface,
    codeTypeface: codeTypeface ?? this.codeTypeface,
    figure: figure ?? this.figure,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    reading: reading ?? this.reading,
    secondary: secondary ?? this.secondary,
    label: label ?? this.label,
    smallLabel: smallLabel ?? this.smallLabel,
    caption: caption ?? this.caption,
    micro: micro ?? this.micro,
    code: code ?? this.code,
  );

  /// These styles with the system's own typefaces named as [platform] knows
  /// them.
  WeTextTheme on(TargetPlatform platform) {
    if (typeface.fontFamily != null && codeTypeface.fontFamily != null) {
      return this;
    }
    final words = typeface.fontFamily == null ? _face(platform) : typeface;
    final mono = codeTypeface.fontFamily == null
        ? _codeFace(platform)
        : codeTypeface;
    final styles = [
      for (final style in _all)
        if (identical(style, code)) mono.apply(style) else words.apply(style),
    ];
    return _of(words, mono, styles);
  }

  static RawTypeface _face(TargetPlatform platform) => switch (platform) {
    TargetPlatform.iOS => const RawTypeface(
      family: 'CupertinoSystemText',
      capHeight: 0.705,
    ),
    TargetPlatform.macOS => const RawTypeface(
      family: '.AppleSystemUIFont',
      capHeight: 0.705,
    ),
    TargetPlatform.windows => const RawTypeface(
      family: 'Segoe UI',
      capHeight: 0.7,
    ),
    TargetPlatform.linux => const RawTypeface(
      family: 'Roboto',
      fallback: [
        'Ubuntu',
        'Cantarell',
        'Noto Sans',
        'DejaVu Sans',
        'Liberation Sans',
        'Arial',
      ],
      capHeight: 0.711,
    ),
    _ => const RawTypeface(family: 'Roboto', capHeight: 0.711),
  };

  // A browser gives Flutter none of the system's typefaces.
  static RawTypeface _codeFace(TargetPlatform platform) => switch (platform) {
    _ when kIsWeb => _dejaVu,
    TargetPlatform.iOS || TargetPlatform.macOS => const RawTypeface(
      family: 'Menlo',
      fallback: ['Courier', _own],
    ),
    TargetPlatform.windows => const RawTypeface(
      family: 'Consolas',
      fallback: ['Courier New', _own],
    ),
    TargetPlatform.linux => const RawTypeface(
      family: 'Liberation Mono',
      fallback: ['DejaVu Sans Mono', _own],
    ),
    _ => const RawTypeface(
      family: 'monospace',
      fallback: ['Roboto Mono', _own],
    ),
  };

  static const String _own = 'packages/we_design_ui/DejaVu Sans Mono';

  static WeTextTheme _of(
    RawTypeface typeface,
    RawTypeface codeTypeface,
    List<TextStyle> all,
  ) => WeTextTheme(
    typeface: typeface,
    codeTypeface: codeTypeface,
    figure: all[0],
    headline: all[1],
    title: all[2],
    heading: all[3],
    body: all[4],
    reading: all[5],
    secondary: all[6],
    label: all[7],
    smallLabel: all[8],
    caption: all[9],
    micro: all[10],
    code: all[11],
  );

  /// These styles, each changed by [change].
  WeTextTheme map(TextStyle Function(TextStyle style) change) =>
      _of(typeface, codeTypeface, _all.map(change).toList());

  List<TextStyle> get _all => [
    figure,
    headline,
    title,
    heading,
    body,
    reading,
    secondary,
    label,
    smallLabel,
    caption,
    micro,
    code,
  ];

  /// Between [a] and [b].
  static WeTextTheme lerp(WeTextTheme a, WeTextTheme b, double t) {
    if (identical(a, b) || a == b) return a;
    final near = t < 0.5 ? a : b, from = a._all, to = b._all;
    return _of(near.typeface, near.codeTypeface, [
      for (var i = 0; i < from.length; i++) TextStyle.lerp(from[i], to[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeTextTheme &&
          other.typeface == typeface &&
          other.codeTypeface == codeTypeface &&
          listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(typeface, codeTypeface, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface))
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('body', body));
  }
}
