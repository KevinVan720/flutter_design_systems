import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';
import 'metrics.dart';

const RawTypeface _dejaVu = RawTypeface(
  family: 'DejaVu Sans Mono',
  package: 'ant_design_ui',
  capHeight: 0.729,
);

/// Loads the font for code in a widget test, which else shows a test font. An
/// app doesn't need it.
///
/// ```dart
/// setUpAll(antLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> antLoadFonts() => rawLoadFonts({
  // In a test it stands in for the systems' own too.
  for (final family in [
    _dejaVu.fontFamily!,
    'monospace',
    'Menlo',
    'Consolas',
    'Liberation Mono',
  ])
    family: const ['packages/ant_design_ui/assets/fonts/DejaVuSansMono.ttf'],
});

/// The text styles: [base] for text, [small] and [large], five headings and
/// [code].
///
/// The font is that of the device, unless you give another. For code in a
/// browser it is DejaVu Sans Mono, which comes with this package.
///
/// ```dart
/// Text('Harbour film', style: AntTheme.of(context).textTheme.heading4)
/// ```
///
/// {@category Theme}
@immutable
class AntTextTheme with Diagnosticable {
  /// Text styles with every value given.
  const AntTextTheme({
    required this.small,
    required this.base,
    required this.large,
    required this.heading1,
    required this.heading2,
    required this.heading3,
    required this.heading4,
    required this.heading5,
    required this.code,
    this.typeface = systemTypeface,
    this.codeTypeface = systemTypeface,
  });

  /// The font of the device.
  static const RawTypeface systemTypeface = RawTypeface();

  /// The text styles of a desktop, in the text colour of [colors]. All sizes
  /// are made from [fontSize].
  factory AntTextTheme.desktop(
    AntColors colors, {
    double fontSize = 14,
    AntDensity density = AntDensity.standard,
    RawTypeface typeface = systemTypeface,
    RawTypeface codeTypeface = systemTypeface,
  }) {
    // Each a step of e to the fifth larger, on even pixels, and 8 between two
    // lines.
    List<double> scale(double base) => [
      for (var i = 0; i < 7; i++)
        if (i == 1)
          base
        else
          (() {
            final size = base * math.pow(math.e, (i - 1) / 5);
            return ((i > 1 ? size.floor() : size.ceil()) ~/ 2 * 2).toDouble();
          })(),
    ];
    var sizes = scale(fontSize);
    if (density == AntDensity.compact) sizes = scale(sizes.first);
    TextStyle face(int i, {bool strong = false, RawTypeface? of}) => _style(
      sizes[i],
      sizes[i] + 8,
      color: colors.text,
      strong: strong,
      typeface: of ?? typeface,
    );
    return AntTextTheme(
      typeface: typeface,
      codeTypeface: codeTypeface,
      small: face(0),
      base: face(1),
      large: face(2),
      heading1: face(6, strong: true),
      heading2: face(5, strong: true),
      heading3: face(4, strong: true),
      heading4: face(3, strong: true),
      heading5: face(2, strong: true),
      code: face(1, of: codeTypeface),
    );
  }

  /// The text styles of a phone, in the text colour of [colors]. A larger
  /// [fontSize] than 14 makes them all larger.
  factory AntTextTheme.mobile(
    AntColors colors, {
    double fontSize = 14,
    RawTypeface typeface = systemTypeface,
    RawTypeface codeTypeface = systemTypeface,
  }) {
    final k = fontSize / 14;
    TextStyle face(
      double size,
      double height, {
      bool strong = false,
      RawTypeface? of,
    }) => _style(
      size * k,
      size * height * k,
      color: colors.text,
      strong: strong,
      weight: FontWeight.w700,
      typeface: of ?? typeface,
    );
    return AntTextTheme(
      typeface: typeface,
      codeTypeface: codeTypeface,
      small: face(13, 1.5),
      base: face(15, 1.4),
      large: face(17, 1.5),
      heading1: face(30, 1.25, strong: true),
      heading2: face(24, 1.3, strong: true),
      heading3: face(20, 1.4, strong: true),
      heading4: face(18, 25 / 18, strong: true),
      heading5: face(15, 1.4, strong: true),
      code: face(14, 1.5, of: codeTypeface),
    );
  }

  static TextStyle _style(
    double size,
    double line, {
    required Color color,
    required bool strong,
    required RawTypeface typeface,
    FontWeight weight = FontWeight.w600,
  }) => TextStyle(
    inherit: false,
    // The registered name and no package, which a style laid over this one
    // would take for its own family too.
    fontFamily: typeface.fontFamily,
    fontFamilyFallback: rawWithKeySigns(
      typeface.fallback.isEmpty ? null : typeface.fallback,
    ),
    fontSize: size,
    height: line / size,
    fontWeight: strong ? weight : FontWeight.w400,
    letterSpacing: 0,
    wordSpacing: 0,
    color: color,
    textBaseline: TextBaseline.alphabetic,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  /// The font for text.
  final RawTypeface typeface;

  /// The font for code.
  final RawTypeface codeTypeface;

  /// Small text: 12, or 10 when compact; 13 on a phone.
  final TextStyle small;

  /// Text: 14, or 12 when compact; 15 on a phone.
  final TextStyle base;

  /// Large text, and the rows of a list on a phone: 16, or 14 when compact; 17
  /// on a phone.
  final TextStyle large;

  /// The largest heading: 38, on a phone 30.
  final TextStyle heading1;

  /// A heading of 30, on a phone 24.
  final TextStyle heading2;

  /// A heading of 24, on a phone 20.
  final TextStyle heading3;

  /// A heading of 20, on a phone 18.
  final TextStyle heading4;

  /// The smallest heading, for the title of a card or a dialog: 16, on a phone
  /// 15.
  final TextStyle heading5;

  /// The style of code.
  final TextStyle code;

  /// These styles with the system fonts of [platform].
  AntTextTheme on(TargetPlatform platform) {
    if (typeface.fontFamily != null && codeTypeface.fontFamily != null) {
      return this;
    }
    final words = typeface.fontFamily == null ? _face(platform) : null;
    final mono = codeTypeface.fontFamily == null ? _codeFace(platform) : null;
    TextStyle s(TextStyle style) => words == null ? style : words.apply(style);
    return AntTextTheme(
      typeface: words ?? typeface,
      codeTypeface: mono ?? codeTypeface,
      small: s(small),
      base: s(base),
      large: s(large),
      heading1: s(heading1),
      heading2: s(heading2),
      heading3: s(heading3),
      heading4: s(heading4),
      heading5: s(heading5),
      code: mono == null ? code : mono.apply(code),
    );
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

  static const String _own = 'packages/ant_design_ui/DejaVu Sans Mono';

  /// A copy with the values you give.
  AntTextTheme copyWith({
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    TextStyle? small,
    TextStyle? base,
    TextStyle? large,
    TextStyle? heading1,
    TextStyle? heading2,
    TextStyle? heading3,
    TextStyle? heading4,
    TextStyle? heading5,
    TextStyle? code,
  }) => AntTextTheme(
    typeface: typeface ?? this.typeface,
    codeTypeface: codeTypeface ?? this.codeTypeface,
    small: small ?? this.small,
    base: base ?? this.base,
    large: large ?? this.large,
    heading1: heading1 ?? this.heading1,
    heading2: heading2 ?? this.heading2,
    heading3: heading3 ?? this.heading3,
    heading4: heading4 ?? this.heading4,
    heading5: heading5 ?? this.heading5,
    code: code ?? this.code,
  );

  /// These styles, each changed by [change].
  AntTextTheme map(TextStyle Function(TextStyle style) change) => copyWith(
    small: change(small),
    base: change(base),
    large: change(large),
    heading1: change(heading1),
    heading2: change(heading2),
    heading3: change(heading3),
    heading4: change(heading4),
    heading5: change(heading5),
    code: change(code),
  );

  /// Between [a] and [b].
  static AntTextTheme lerp(AntTextTheme a, AntTextTheme b, double t) {
    if (identical(a, b) || a == b) return a;
    final near = t < 0.5 ? a : b;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return AntTextTheme(
      typeface: near.typeface,
      codeTypeface: near.codeTypeface,
      small: s(a.small, b.small),
      base: s(a.base, b.base),
      large: s(a.large, b.large),
      heading1: s(a.heading1, b.heading1),
      heading2: s(a.heading2, b.heading2),
      heading3: s(a.heading3, b.heading3),
      heading4: s(a.heading4, b.heading4),
      heading5: s(a.heading5, b.heading5),
      code: s(a.code, b.code),
    );
  }

  List<Object> get _all => [
    typeface,
    codeTypeface,
    small,
    base,
    large,
    heading1,
    heading2,
    heading3,
    heading4,
    heading5,
    code,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AntTextTheme && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface))
      ..add(DiagnosticsProperty<TextStyle>('base', base));
  }
}
