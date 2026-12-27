import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';
import 'scale.dart';

/// The package that bundles the two typefaces.
const String spectrumFontPackage = 'spectrum_ui';

/// The family name of the typeface of all words.
const String spectrumFontFamily = 'Frame Sans';

/// The family name of the typeface of code.
const String spectrumCodeFontFamily = 'Frame Code';

/// Loads the typefaces Spectrum bundles into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` doesn't, and draws text in its test font until a test loads
/// them:
///
/// ```dart
/// setUpAll(spectrumLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> spectrumLoadFonts() => rawLoadFonts({
  for (final (family, file) in const [
    (spectrumFontFamily, 'FrameSans'),
    (spectrumCodeFontFamily, 'FrameCode'),
  ])
    'packages/$spectrumFontPackage/$family': [
      'packages/$spectrumFontPackage/assets/fonts/$file.ttf',
    ],
});

/// One kind of words in its sizes, each about an eighth larger than the one
/// before it.
///
/// ```dart
/// Text('Files', style: SpectrumTheme.of(context).textTheme.title.l)
/// ```
///
/// {@category Theme}
@immutable
class SpectrumTypeSizes {
  /// The sizes from [xs] to [xxxl].
  const SpectrumTypeSizes({
    required this.xs,
    required this.s,
    required this.m,
    required this.l,
    required this.xl,
    required this.xxl,
    required this.xxxl,
  });

  /// Extra small.
  final TextStyle xs;

  /// Small.
  final TextStyle s;

  /// Medium: the usual one.
  final TextStyle m;

  /// Large.
  final TextStyle l;

  /// Extra large.
  final TextStyle xl;

  /// Twice extra large.
  final TextStyle xxl;

  /// Three times extra large.
  final TextStyle xxxl;

  List<TextStyle> get _all => [xs, s, m, l, xl, xxl, xxxl];

  /// The words of a control of [size].
  TextStyle of(SpectrumSize size) => switch (size) {
    SpectrumSize.xs => xs,
    SpectrumSize.s => s,
    SpectrumSize.m => m,
    SpectrumSize.l => l,
    SpectrumSize.xl => xl,
  };

  /// Every size with [change] made to it.
  SpectrumTypeSizes map(TextStyle Function(TextStyle style) change) =>
      SpectrumTypeSizes(
        xs: change(xs),
        s: change(s),
        m: change(m),
        l: change(l),
        xl: change(xl),
        xxl: change(xxl),
        xxxl: change(xxxl),
      );

  /// Between [a] and [b].
  static SpectrumTypeSizes lerp(
    SpectrumTypeSizes a,
    SpectrumTypeSizes b,
    double t,
  ) {
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return SpectrumTypeSizes(
      xs: s(a.xs, b.xs),
      s: s(a.s, b.s),
      m: s(a.m, b.m),
      l: s(a.l, b.l),
      xl: s(a.xl, b.xl),
      xxl: s(a.xxl, b.xxl),
      xxxl: s(a.xxxl, b.xxxl),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpectrumTypeSizes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);
}

/// Spectrum's type: [ui] for the words of controls, [body] for text that is
/// read, [title] for the names of things, [heading] for the names of pages and
/// their sections, [detail] for small quiet words and [code].
///
/// The sizes are a pointer's or a finger's, by [scale].
///
/// {@category Theme}
@immutable
class SpectrumTextTheme with Diagnosticable {
  /// Every style given.
  const SpectrumTextTheme({
    required this.ui,
    required this.body,
    required this.title,
    required this.heading,
    required this.detail,
    required this.code,
    this.typeface = frameSans,
    this.codeTypeface = frameCode,
    this.scale = SpectrumScale.medium,
  });

  /// The typeface of all words, bundled: Source Sans 3 with fewer characters.
  static const RawTypeface frameSans = RawTypeface(
    family: spectrumFontFamily,
    package: spectrumFontPackage,
    capHeight: 0.656,
  );

  /// The typeface of code, bundled: Source Code Pro with fewer characters.
  static const RawTypeface frameCode = RawTypeface(
    family: spectrumCodeFontFamily,
    package: spectrumFontPackage,
    capHeight: 0.656,
  );

  /// The type in [colors]' tones at [scale], its words set in [typeface] and
  /// its code in [codeTypeface].
  factory SpectrumTextTheme.from(
    SpectrumColors colors, {
    RawTypeface typeface = frameSans,
    RawTypeface codeTypeface = frameCode,
    SpectrumScale scale = SpectrumScale.medium,
  }) {
    TextStyle face(
      int step, {
      required int weight,
      required Color color,
      double? height,
      RawTypeface? of,
    }) {
      final own = of ?? typeface;
      final bundled = own == frameSans || own == frameCode;
      final size = (scale.fontSize * math.pow(1.125, step)).roundToDouble();
      return TextStyle(
        inherit: false,
        // The registered name and no package, which a style laid over this one
        // would take for its own family too.
        fontFamily: own.fontFamily,
        fontFamilyFallback: rawWithKeySigns(own.fallback),
        fontSize: size,
        height: height ?? _lineHeight(size) / size,
        fontWeight: FontWeight.values[weight ~/ 100 - 1],
        fontVariations: bundled
            ? [FontVariation.weight(weight.toDouble())]
            : null,
        fontFeatures: own == frameSans
            ? const [FontFeature.proportionalFigures()]
            : null,
        letterSpacing: 0,
        wordSpacing: 0,
        color: color,
        textBaseline: TextBaseline.alphabetic,
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      );
    }

    SpectrumTypeSizes sizes(
      List<int> steps, {
      required int weight,
      required Color color,
      double? height,
      RawTypeface? of,
    }) {
      TextStyle at(int i) =>
          face(steps[i], weight: weight, color: color, height: height, of: of);
      return SpectrumTypeSizes(
        xs: at(0),
        s: at(1),
        m: at(2),
        l: at(3),
        xl: at(4),
        xxl: at(5),
        xxxl: at(6),
      );
    }

    return SpectrumTextTheme(
      typeface: typeface,
      codeTypeface: codeTypeface,
      scale: scale,
      ui: sizes(const [-2, -1, 0, 1, 2, 3, 4], weight: 400, color: colors.body),
      body: sizes(
        const [-1, 0, 1, 2, 3, 4, 5],
        weight: 400,
        color: colors.body,
        height: 1.5,
      ),
      title: sizes(
        const [-1, 0, 1, 2, 3, 4, 5],
        weight: 700,
        color: colors.heading,
      ),
      heading: sizes(
        const [2, 3, 4, 6, 8, 10, 12],
        weight: 800,
        color: colors.heading,
      ),
      detail: sizes(
        const [-2, -1, 0, 1, 2, 3, 4],
        weight: 500,
        color: colors.detail,
      ),
      code: sizes(
        const [-1, 0, 1, 2, 3, 4, 5],
        weight: 400,
        color: colors.body,
        height: 1.5,
        of: codeTypeface,
      ),
    );
  }

  // From 1.3 of a size of 10 down to 1.15 of one of 32, on even pixels.
  static double _lineHeight(double size) =>
      (size * (1.15 + (1 - (math.min(32, size) - 10) / 22) * 0.15) / 2)
          .roundToDouble() *
      2;

  /// The face the words are set in.
  final RawTypeface typeface;

  /// The face code is set in.
  final RawTypeface codeTypeface;

  /// Whose sizes these are, a pointer's or a finger's.
  final SpectrumScale scale;

  /// The words of controls: 14, or 17 for a finger.
  final SpectrumTypeSizes ui;

  /// Text that is read, with more room between its lines.
  final SpectrumTypeSizes body;

  /// The names of things: a card, a dialog.
  final SpectrumTypeSizes title;

  /// The names of pages and of their sections.
  final SpectrumTypeSizes heading;

  /// Small quiet words.
  final SpectrumTypeSizes detail;

  /// Code.
  final SpectrumTypeSizes code;

  /// These styles at the sizes of [scale].
  SpectrumTextTheme at(SpectrumScale scale) {
    if (scale == this.scale) return this;
    TextStyle s(TextStyle style) {
      final was = style.fontSize ?? this.scale.fontSize;
      // Back to the step it stands on, then the same step of the other scale.
      final step = math.log(was / this.scale.fontSize) / math.log(1.125);
      final size = (scale.fontSize * math.pow(1.125, step.round()))
          .roundToDouble();
      final own = style.height;
      return style.copyWith(
        fontSize: size,
        height: own == null || own == 1.5 ? own : _lineHeight(size) / size,
      );
    }

    return SpectrumTextTheme(
      typeface: typeface,
      codeTypeface: codeTypeface,
      scale: scale,
      ui: ui.map(s),
      body: body.map(s),
      title: title.map(s),
      heading: heading.map(s),
      detail: detail.map(s),
      code: code.map(s),
    );
  }

  /// A copy with the styles given changed.
  SpectrumTextTheme copyWith({
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    SpectrumTypeSizes? ui,
    SpectrumTypeSizes? body,
    SpectrumTypeSizes? title,
    SpectrumTypeSizes? heading,
    SpectrumTypeSizes? detail,
    SpectrumTypeSizes? code,
  }) => SpectrumTextTheme(
    typeface: typeface ?? this.typeface,
    codeTypeface: codeTypeface ?? this.codeTypeface,
    scale: scale,
    ui: ui ?? this.ui,
    body: body ?? this.body,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    detail: detail ?? this.detail,
    code: code ?? this.code,
  );

  /// Every style with [change] made to it.
  SpectrumTextTheme map(TextStyle Function(TextStyle style) change) => copyWith(
    ui: ui.map(change),
    body: body.map(change),
    title: title.map(change),
    heading: heading.map(change),
    detail: detail.map(change),
    code: code.map(change),
  );

  /// Between [a] and [b].
  static SpectrumTextTheme lerp(
    SpectrumTextTheme a,
    SpectrumTextTheme b,
    double t,
  ) {
    if (identical(a, b) || a == b) return a;
    final near = t < 0.5 ? a : b;
    return SpectrumTextTheme(
      typeface: near.typeface,
      codeTypeface: near.codeTypeface,
      scale: near.scale,
      ui: SpectrumTypeSizes.lerp(a.ui, b.ui, t),
      body: SpectrumTypeSizes.lerp(a.body, b.body, t),
      title: SpectrumTypeSizes.lerp(a.title, b.title, t),
      heading: SpectrumTypeSizes.lerp(a.heading, b.heading, t),
      detail: SpectrumTypeSizes.lerp(a.detail, b.detail, t),
      code: SpectrumTypeSizes.lerp(a.code, b.code, t),
    );
  }

  List<Object> get _all => [
    typeface,
    codeTypeface,
    scale,
    ui,
    body,
    title,
    heading,
    detail,
    code,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpectrumTextTheme && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface))
      ..add(EnumProperty<SpectrumScale>('scale', scale))
      ..add(DiagnosticsProperty<TextStyle>('ui', ui.m))
      ..add(DiagnosticsProperty<TextStyle>('body', body.m));
  }
}
