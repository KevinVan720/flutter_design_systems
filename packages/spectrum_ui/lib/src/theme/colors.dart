// The colours are those of Spectrum 2 in React Spectrum.
// Copyright Adobe, Apache License 2.0; changed into Dart.
// See THIRD_PARTY_NOTICES.

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'palette.dart';

/// Spectrum's colours: the grounds a page stands on, the tones of its words,
/// and the ramps of the accent and of what is good, wrong or needs a look.
///
/// ```dart
/// SpectrumThemeData.light().copyWith(
///   colors: SpectrumColors.light.copyWith(base: const Color(0xFFFFFDF8)),
/// )
/// ```
///
/// {@category Theme}
@immutable
class SpectrumColors with Diagnosticable {
  /// Every colour given.
  const SpectrumColors({
    required this.brightness,
    required this.palette,
    required this.accent,
    required this.informative,
    required this.positive,
    required this.notice,
    required this.negative,
    required this.base,
    required this.layer1,
    required this.layer2,
    required this.pasteboard,
    required this.heading,
    required this.body,
    required this.subdued,
    required this.detail,
    required this.neutral,
    required this.disabled,
    required this.disabledFill,
    required this.line,
    required this.focus,
    required this.scrim,
  });

  /// The light look with [accent] as its accent.
  factory SpectrumColors.lightWith(SpectrumRamp accent) =>
      light.withAccent(accent);

  /// The dark look with [accent] as its accent.
  factory SpectrumColors.darkWith(SpectrumRamp accent) =>
      dark.withAccent(accent);

  /// The colours of the light look.
  static final SpectrumColors light = _of(
    Brightness.light,
    SpectrumPalette.light,
  );

  /// The colours of the dark look.
  static final SpectrumColors dark = _of(Brightness.dark, SpectrumPalette.dark);

  static SpectrumColors _of(Brightness brightness, SpectrumPalette palette) {
    final gray = palette.gray;
    final isDark = brightness == Brightness.dark;
    return SpectrumColors(
      brightness: brightness,
      palette: palette,
      accent: palette[SpectrumHue.blue],
      informative: palette[SpectrumHue.blue],
      positive: palette[SpectrumHue.green],
      notice: palette[SpectrumHue.orange],
      negative: palette[SpectrumHue.red],
      base: gray[25],
      layer1: gray[50],
      layer2: gray[isDark ? 75 : 25],
      pasteboard: gray[isDark ? 25 : 100],
      heading: gray[900],
      body: gray[800],
      subdued: gray[700],
      detail: gray[600],
      neutral: gray[isDark ? 500 : 700],
      disabled: gray[400],
      disabledFill: gray[100],
      line: gray[300],
      focus: palette[SpectrumHue.blue][800],
      scrim: const Color(0x70000000),
    );
  }

  /// Whether this is the light or the dark look.
  final Brightness brightness;

  /// Grey and the eighteen hues, in steps.
  final SpectrumPalette palette;

  /// The accent: a page's main action, links, what is in progress.
  final SpectrumRamp accent;

  /// What informs.
  final SpectrumRamp informative;

  /// What went well.
  final SpectrumRamp positive;

  /// What needs a look.
  final SpectrumRamp notice;

  /// What is wrong or destroys something.
  final SpectrumRamp negative;

  /// The page, and the content on a frame.
  final Color base;

  /// The frame round the content, and a quiet card on [base].
  final Color layer1;

  /// What stands over the page: a card on a frame, a menu, a dialog.
  final Color layer2;

  /// The ground of an editor, behind what is worked on.
  final Color pasteboard;

  /// Headings and titles.
  final Color heading;

  /// Words and icons.
  final Color body;

  /// Second lines, a field's name, help under it.
  final Color subdued;

  /// The smallest words.
  final Color detail;

  /// What fills a badge or a box that says nothing in particular.
  final Color neutral;

  /// Words of what is off.
  final Color disabled;

  /// The fill of what is off.
  final Color disabledFill;

  /// Lines between things and round a field.
  final Color line;

  /// The ring of keyboard focus.
  final Color focus;

  /// What lies over the page under a dialog.
  final Color scrim;

  /// Whether this is the dark look.
  bool get isDark => brightness == Brightness.dark;

  /// Grey in its steps.
  SpectrumRamp get gray => palette.gray;

  /// What fills a piece of [ramp] with white words on it, at rest and under a
  /// pointer: a main button, a chosen tool.
  (Color, Color) strongFill(SpectrumRamp ramp) =>
      isDark ? (ramp[700], ramp[600]) : (ramp[900], ramp[1000]);

  /// What fills a piece of [ramp] that only shows its colour: a badge, a bar of
  /// progress.
  Color fill(SpectrumRamp ramp) => ramp[isDark ? 800 : 900];

  /// A pale ground of [ramp] for dark words, or a deep one in the dark look.
  Color subtle(SpectrumRamp ramp) => ramp[isDark ? 300 : 200];

  /// The colour of a dot or a small mark of [ramp].
  Color mark(SpectrumRamp ramp) => ramp[isDark ? 900 : 800];

  /// What fills a piece in [hue].
  Color fillOf(SpectrumHue hue) =>
      palette[hue][isDark ? hue.fill.$2 : hue.fill.$1];

  /// The colour of a dot or a bar in [hue].
  Color markOf(SpectrumHue hue) =>
      palette[hue][isDark ? hue.mark.$2 : hue.mark.$1];

  /// These colours with [accent] as the accent. The ring of focus follows it.
  SpectrumColors withAccent(SpectrumRamp accent) =>
      copyWith(accent: accent, focus: accent[800]);

  /// These colours for someone who asks for more contrast: quiet words, lines
  /// and fills are stronger.
  SpectrumColors get strong => copyWith(
    palette: palette.strong(dark: isDark),
    accent: accent.strong(dark: isDark),
    informative: informative.strong(dark: isDark),
    positive: positive.strong(dark: isDark),
    notice: notice.strong(dark: isDark),
    negative: negative.strong(dark: isDark),
    heading: gray[1000],
    body: gray[1000],
    subdued: gray[900],
    detail: gray[800],
    neutral: gray[isDark ? 400 : 800],
    disabled: gray[600],
    line: gray[600],
    focus: accent[isDark ? 1100 : 1000],
  );

  /// A copy with the colours given changed.
  SpectrumColors copyWith({
    SpectrumPalette? palette,
    SpectrumRamp? accent,
    SpectrumRamp? informative,
    SpectrumRamp? positive,
    SpectrumRamp? notice,
    SpectrumRamp? negative,
    Color? base,
    Color? layer1,
    Color? layer2,
    Color? pasteboard,
    Color? heading,
    Color? body,
    Color? subdued,
    Color? detail,
    Color? neutral,
    Color? disabled,
    Color? disabledFill,
    Color? line,
    Color? focus,
    Color? scrim,
  }) => SpectrumColors(
    brightness: brightness,
    palette: palette ?? this.palette,
    accent: accent ?? this.accent,
    informative: informative ?? this.informative,
    positive: positive ?? this.positive,
    notice: notice ?? this.notice,
    negative: negative ?? this.negative,
    base: base ?? this.base,
    layer1: layer1 ?? this.layer1,
    layer2: layer2 ?? this.layer2,
    pasteboard: pasteboard ?? this.pasteboard,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    subdued: subdued ?? this.subdued,
    detail: detail ?? this.detail,
    neutral: neutral ?? this.neutral,
    disabled: disabled ?? this.disabled,
    disabledFill: disabledFill ?? this.disabledFill,
    line: line ?? this.line,
    focus: focus ?? this.focus,
    scrim: scrim ?? this.scrim,
  );

  /// Between [a] and [b].
  static SpectrumColors lerp(SpectrumColors a, SpectrumColors b, double t) {
    if (identical(a, b) || a == b) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return SpectrumColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      palette: SpectrumPalette.lerp(a.palette, b.palette, t),
      accent: SpectrumRamp.lerp(a.accent, b.accent, t),
      informative: SpectrumRamp.lerp(a.informative, b.informative, t),
      positive: SpectrumRamp.lerp(a.positive, b.positive, t),
      notice: SpectrumRamp.lerp(a.notice, b.notice, t),
      negative: SpectrumRamp.lerp(a.negative, b.negative, t),
      base: c(a.base, b.base),
      layer1: c(a.layer1, b.layer1),
      layer2: c(a.layer2, b.layer2),
      pasteboard: c(a.pasteboard, b.pasteboard),
      heading: c(a.heading, b.heading),
      body: c(a.body, b.body),
      subdued: c(a.subdued, b.subdued),
      detail: c(a.detail, b.detail),
      neutral: c(a.neutral, b.neutral),
      disabled: c(a.disabled, b.disabled),
      disabledFill: c(a.disabledFill, b.disabledFill),
      line: c(a.line, b.line),
      focus: c(a.focus, b.focus),
      scrim: c(a.scrim, b.scrim),
    );
  }

  List<Object> get _all => [
    brightness,
    palette,
    accent,
    informative,
    positive,
    notice,
    negative,
    base,
    layer1,
    layer2,
    pasteboard,
    heading,
    body,
    subdued,
    detail,
    neutral,
    disabled,
    disabledFill,
    line,
    focus,
    scrim,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpectrumColors && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('accent', accent[900]))
      ..add(ColorProperty('base', base))
      ..add(ColorProperty('layer1', layer1))
      ..add(ColorProperty('layer2', layer2))
      ..add(ColorProperty('body', body));
  }
}
