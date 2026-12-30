import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

const RawTypeface _dejaVu = RawTypeface(
  family: 'DejaVu Sans Mono',
  package: 'we_design_ui',
  capHeight: 0.729,
);

/// Loads the font for code in a widget test, which otherwise draws text in a
/// test font. An app doesn't need it.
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

/// The text styles of a theme.
///
/// Unless you give another font, text is in the font of the device. So is code,
/// but in a browser it is in DejaVu Sans Mono, which comes with the package.
///
/// ```dart
/// Text('Harbour film', style: WeTheme.of(context).textTheme.title)
/// ```
///
/// {@category Theme}
@immutable
class WeTextTheme with Diagnosticable {
  /// Text styles with every value given.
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

  /// The font of the device.
  static const RawTypeface systemTypeface = RawTypeface();

  /// The text styles in [colors], with [typeface] for text and [codeTypeface]
  /// for code.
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

  /// The font for text.
  final RawTypeface typeface;

  /// The font for code.
  final RawTypeface codeTypeface;

  /// A large number, such as a price: 27.
  final TextStyle figure;

  /// The title of a form or a result: 22.
  final TextStyle headline;

  /// The title of a page or a dialog: 17.
  final TextStyle title;

  /// The title of a sheet or a panel: 15.
  final TextStyle heading;

  /// The text of rows, fields and dialogs: 17.
  final TextStyle body;

  /// Longer text to read, with more space between its lines: 17.
  final TextStyle reading;

  /// Less important text, such as the second line of a row or a hint: 14.
  final TextStyle secondary;

  /// The label of a button: 17.
  final TextStyle label;

  /// The label of a small button: 14.
  final TextStyle smallLabel;

  /// Small text, such as a note or a badge: 12.
  final TextStyle caption;

  /// The label below an icon of a tab bar: 10.
  final TextStyle micro;

  /// Code: 14.
  final TextStyle code;

  /// A copy with the values you give.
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

  /// These styles with the system fonts of [platform].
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
