import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'palette.dart';

/// The colours for one meaning, such as an error: the colour, how it changes
/// when hovered and pressed, and its pale backgrounds and borders.
///
/// {@category Theme}
@immutable
class AntTone with Diagnosticable {
  /// Colours with every value given.
  const AntTone({
    required this.base,
    required this.hover,
    required this.active,
    required this.bg,
    required this.bgHover,
    required this.bgActive,
    required this.border,
    required this.borderHover,
    required this.outline,
  });

  /// The desktop colours made from [color], by Ant Design's rule.
  ///
  /// When hovered, the colour gets lighter by one step, or by two with
  /// [isQuiet].
  factory AntTone.from(
    Color color, {
    bool dark = false,
    bool isQuiet = false,
    Color container = const Color(0xFFFFFFFF),
  }) {
    final p = AntPalette.from(color, dark: dark);
    return AntTone(
      base: p[6],
      hover: isQuiet ? p[4] : p[dark ? 7 : 5],
      active: p[dark ? 5 : 7],
      bg: p[1],
      bgHover: p[2],
      bgActive: p[3],
      border: p[3],
      borderHover: p[4],
      outline: antClear(p[1], container),
    );
  }

  /// The phone colours made from [color]. Nothing is hovered there, and the
  /// colour stays the same when pressed.
  factory AntTone.mobile(
    Color color, {
    Color? bg,
    bool dark = false,
    Color container = const Color(0xFFFFFFFF),
  }) {
    final ground =
        bg ??
        (dark
            ? antMix(const Color(0xFF000000), color, 0.265)
            : antMix(const Color(0xFFFFFFFF), color, 0.1));
    return AntTone(
      base: color,
      hover: color,
      active: color,
      bg: ground,
      bgHover: ground,
      bgActive: ground,
      border: antMix(ground, color, 0.4),
      borderHover: color,
      outline: color.withValues(alpha: 0.1),
    );
  }

  /// The colour.
  final Color base;

  /// The colour when hovered.
  final Color hover;

  /// The colour when pressed.
  final Color active;

  /// The pale background of a selected row or a message.
  final Color bg;

  /// The pale background when hovered.
  final Color bgHover;

  /// The pale background when pressed.
  final Color bgActive;

  /// The border on a pale background. The one of the main colour is also the
  /// focus ring.
  final Color border;

  /// That border when hovered.
  final Color borderHover;

  /// The band around a focused field.
  final Color outline;

  /// Between [a] and [b].
  static AntTone lerp(AntTone a, AntTone b, double t) {
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return AntTone(
      base: c(a.base, b.base),
      hover: c(a.hover, b.hover),
      active: c(a.active, b.active),
      bg: c(a.bg, b.bg),
      bgHover: c(a.bgHover, b.bgHover),
      bgActive: c(a.bgActive, b.bgActive),
      border: c(a.border, b.border),
      borderHover: c(a.borderHover, b.borderHover),
      outline: c(a.outline, b.outline),
    );
  }

  /// A copy with the values you give.
  AntTone copyWith({
    Color? base,
    Color? hover,
    Color? active,
    Color? bg,
    Color? bgHover,
    Color? bgActive,
    Color? border,
    Color? borderHover,
    Color? outline,
  }) => AntTone(
    base: base ?? this.base,
    hover: hover ?? this.hover,
    active: active ?? this.active,
    bg: bg ?? this.bg,
    bgHover: bgHover ?? this.bgHover,
    bgActive: bgActive ?? this.bgActive,
    border: border ?? this.border,
    borderHover: borderHover ?? this.borderHover,
    outline: outline ?? this.outline,
  );

  List<Color> get _all => [
    base,
    hover,
    active,
    bg,
    bgHover,
    bgActive,
    border,
    borderHover,
    outline,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AntTone && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('base', base))
      ..add(ColorProperty('hover', hover))
      ..add(ColorProperty('active', active))
      ..add(ColorProperty('bg', bg));
  }
}

/// The colours of a theme, by what they are for.
///
/// {@category Theme}
@immutable
class AntColors with Diagnosticable {
  /// Colours with every value given.
  const AntColors({
    required this.brightness,
    this.isStrong = false,
    required this.primary,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.link,
    required this.text,
    required this.textSecondary,
    required this.textTertiary,
    required this.textQuaternary,
    required this.onSolid,
    required this.fill,
    required this.fillSecondary,
    required this.fillTertiary,
    required this.fillQuaternary,
    required this.solid,
    required this.solidHover,
    required this.solidActive,
    required this.onNeutral,
    required this.layout,
    required this.container,
    required this.elevated,
    required this.spotlight,
    required this.border,
    required this.borderSecondary,
    required this.split,
    required this.mask,
    required this.sider,
  });

  /// Ant Design's blue, the main colour by default.
  static const Color daybreak = Color(0xFF1677FF);

  /// The colours of the desktop, or with [dark] those of its dark mode. The
  /// others are made from the main colour and from four that say how something
  /// went.
  factory AntColors.desktop({
    bool dark = false,
    Color primary = daybreak,
    Color success = const Color(0xFF52C41A),
    Color warning = const Color(0xFFFAAD14),
    Color error = const Color(0xFFFF4D4F),
    Color info = daybreak,
  }) {
    final container = Color(dark ? 0xFF141414 : 0xFFFFFFFF);
    AntTone tone(Color color, {bool isQuiet = false}) =>
        AntTone.from(color, dark: dark, isQuiet: isQuiet, container: container);
    Color ink(double share) => dark
        ? Color.fromRGBO(255, 255, 255, share)
        : Color.fromRGBO(0, 0, 0, share);
    final main = tone(primary);
    return AntColors(
      brightness: dark ? Brightness.dark : Brightness.light,
      // A chosen row on a dark page stands out by two steps more.
      primary: dark
          ? main.copyWith(
              bg: main.border,
              bgHover: main.borderHover,
              outline: antClear(main.border, container),
            )
          : main,
      success: tone(success, isQuiet: true),
      warning: tone(warning, isQuiet: true),
      error: tone(error),
      info: tone(info, isQuiet: true),
      link: tone(info, isQuiet: true),
      text: ink(dark ? 0.85 : 0.88),
      textSecondary: ink(0.65),
      textTertiary: ink(0.45),
      textQuaternary: ink(0.25),
      onSolid: const Color(0xFFFFFFFF),
      fill: ink(dark ? 0.18 : 0.15),
      fillSecondary: ink(dark ? 0.12 : 0.06),
      fillTertiary: ink(dark ? 0.08 : 0.04),
      fillQuaternary: ink(dark ? 0.04 : 0.02),
      solid: ink(dark ? 0.95 : 1),
      solidHover: ink(dark ? 1 : 0.75),
      solidActive: ink(dark ? 0.9 : 0.95),
      onNeutral: Color(dark ? 0xFF000000 : 0xFFFFFFFF),
      layout: Color(dark ? 0xFF000000 : 0xFFF5F5F5),
      container: container,
      elevated: Color(dark ? 0xFF1F1F1F : 0xFFFFFFFF),
      spotlight: dark ? const Color(0xFF424242) : ink(0.85),
      border: Color(dark ? 0xFF424242 : 0xFFD9D9D9),
      borderSecondary: Color(dark ? 0xFF303030 : 0xFFF0F0F0),
      split: dark
          ? const Color.fromRGBO(253, 253, 253, 0.12)
          : const Color.fromRGBO(5, 5, 5, 0.06),
      mask: const Color.fromRGBO(0, 0, 0, 0.45),
      sider: const Color(0xFF001529),
    );
  }

  /// The colours of a phone, as in Ant Design Mobile, or with [dark] those of
  /// its dark mode.
  ///
  /// In dark mode the colours you give get a little lighter.
  ///
  /// For a page with another background, change the four greys too, [fill] to
  /// [fillQuaternary], with [copyWith].
  factory AntColors.mobile({
    bool dark = false,
    Color primary = daybreak,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
  }) {
    const white = Color(0xFFFFFFFF);
    final container = Color(dark ? 0xFF1A1A1A : 0xFFFFFFFF);
    Color lit(Color color) => dark ? antMix(color, white, 0.112) : color;
    AntTone tone(Color color, {Color? bg}) =>
        AntTone.mobile(color, bg: bg, dark: dark, container: container);
    final main = tone(lit(primary));
    final text = Color(dark ? 0xFFE6E6E6 : 0xFF333333);
    final light = Color(dark ? 0xFF4D4D4D : 0xFFCCCCCC);
    final line = Color(dark ? 0xFF2B2B2B : 0xFFEEEEEE);
    final box = Color(dark ? 0xFF0A0A0A : 0xFFF5F5F5);
    return AntColors(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: main,
      success: tone(
        success == null ? Color(dark ? 0xFF34B368 : 0xFF00B578) : lit(success),
      ),
      warning: tone(
        warning == null ? Color(dark ? 0xFFFFA930 : 0xFFFF8F1F) : lit(warning),
      ),
      error: tone(
        error == null ? Color(dark ? 0xFFFF4A58 : 0xFFFF3141) : lit(error),
      ),
      info: info == null ? main : tone(lit(info)),
      link: info == null ? main : tone(lit(info)),
      text: text,
      textSecondary: Color(dark ? 0xFFB3B3B3 : 0xFF666666),
      textTertiary: Color(dark ? 0xFF808080 : 0xFF999999),
      textQuaternary: light,
      onSolid: white,
      fill: line,
      fillSecondary: line,
      fillTertiary: box,
      fillQuaternary: box,
      solid: text,
      solidHover: text,
      solidActive: text,
      onNeutral: container,
      layout: box,
      container: container,
      elevated: container,
      spotlight: const Color.fromRGBO(0, 0, 0, 0.75),
      border: line,
      borderSecondary: line,
      split: line,
      mask: const Color.fromRGBO(0, 0, 0, 0.55),
      sider: const Color(0xFF001529),
    );
  }

  /// Whether it is light or dark.
  final Brightness brightness;

  /// Whether they are the stronger colours for high contrast.
  final bool isStrong;

  /// The main colour, for the main button and what is selected.
  final AntTone primary;

  /// The colour for a success.
  final AntTone success;

  /// The colour for a warning.
  final AntTone warning;

  /// The colour for an error or a destructive action.
  final AntTone error;

  /// The colour for information.
  final AntTone info;

  /// The colour of a link.
  final AntTone link;

  /// The text.
  final Color text;

  /// Less important text.
  final Color textSecondary;

  /// Notes, and the icons in a field.
  final Color textTertiary;

  /// The text in an empty field, and disabled text.
  final Color textQuaternary;

  /// The text on a filled background.
  final Color onSolid;

  /// The strongest grey background, for something pressed.
  final Color fill;

  /// The grey background of something hovered, and of a track.
  final Color fillSecondary;

  /// A grey background.
  final Color fillTertiary;

  /// The faintest grey background.
  final Color fillQuaternary;

  /// A black background, or a white one in dark mode.
  final Color solid;

  /// That background when hovered.
  final Color solidHover;

  /// That background when pressed.
  final Color solidActive;

  /// The text on [solid].
  final Color onNeutral;

  /// The background of a page.
  final Color layout;

  /// The background of cards, fields and buttons.
  final Color container;

  /// The background of what is above the page, such as a menu or a dialog.
  final Color elevated;

  /// The background of a tooltip.
  final Color spotlight;

  /// The border of a field or a button.
  final Color border;

  /// The border of a card, and the lines in it.
  final Color borderSecondary;

  /// A line between two things, on any background.
  final Color split;

  /// The layer over the page behind a dialog.
  final Color mask;

  /// The background of a dark side menu, the same in light and dark mode.
  final Color sider;

  /// Whether these are the colours of dark mode.
  bool get isDark => brightness == Brightness.dark;

  /// The steps of [hue], in light or dark mode as these colours are.
  AntPalette hue(AntHue hue) {
    final own = AntPalette.of(hue, dark: isDark);
    return isStrong ? own.strong(dark: isDark) : own;
  }

  /// These colours with stronger texts and borders, for high contrast.
  AntColors get strong {
    final ink = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    AntTone deep(AntTone tone) {
      final base = antDeep(tone.base, dark: isDark);
      final next = antMix(base, ink, 0.25);
      return tone.copyWith(
        base: base,
        hover: next,
        active: next,
        border: base,
        borderHover: base,
        outline: base.withValues(alpha: 0.35),
      );
    }

    return copyWith(
      isStrong: true,
      primary: deep(primary),
      success: deep(success),
      warning: deep(warning),
      error: deep(error),
      info: deep(info),
      link: deep(link),
      text: ink,
      textSecondary: ink,
      textTertiary: ink.withValues(alpha: 0.8),
      textQuaternary: ink.withValues(alpha: 0.65),
      onSolid: isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
      border: ink.withValues(alpha: 0.65),
      borderSecondary: ink.withValues(alpha: 0.45),
      split: ink.withValues(alpha: 0.45),
    );
  }

  /// A copy with the values you give.
  AntColors copyWith({
    bool? isStrong,
    AntTone? primary,
    AntTone? success,
    AntTone? warning,
    AntTone? error,
    AntTone? info,
    AntTone? link,
    Color? text,
    Color? textSecondary,
    Color? textTertiary,
    Color? textQuaternary,
    Color? onSolid,
    Color? fill,
    Color? fillSecondary,
    Color? fillTertiary,
    Color? fillQuaternary,
    Color? solid,
    Color? solidHover,
    Color? solidActive,
    Color? onNeutral,
    Color? layout,
    Color? container,
    Color? elevated,
    Color? spotlight,
    Color? border,
    Color? borderSecondary,
    Color? split,
    Color? mask,
    Color? sider,
  }) => AntColors(
    brightness: brightness,
    isStrong: isStrong ?? this.isStrong,
    primary: primary ?? this.primary,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    info: info ?? this.info,
    link: link ?? this.link,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary,
    textQuaternary: textQuaternary ?? this.textQuaternary,
    onSolid: onSolid ?? this.onSolid,
    fill: fill ?? this.fill,
    fillSecondary: fillSecondary ?? this.fillSecondary,
    fillTertiary: fillTertiary ?? this.fillTertiary,
    fillQuaternary: fillQuaternary ?? this.fillQuaternary,
    solid: solid ?? this.solid,
    solidHover: solidHover ?? this.solidHover,
    solidActive: solidActive ?? this.solidActive,
    onNeutral: onNeutral ?? this.onNeutral,
    layout: layout ?? this.layout,
    container: container ?? this.container,
    elevated: elevated ?? this.elevated,
    spotlight: spotlight ?? this.spotlight,
    border: border ?? this.border,
    borderSecondary: borderSecondary ?? this.borderSecondary,
    split: split ?? this.split,
    mask: mask ?? this.mask,
    sider: sider ?? this.sider,
  );

  /// Between [a] and [b].
  static AntColors lerp(AntColors a, AntColors b, double t) {
    if (identical(a, b) || a == b) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    AntTone tone(AntTone x, AntTone y) => AntTone.lerp(x, y, t);
    return AntColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      isStrong: t < 0.5 ? a.isStrong : b.isStrong,
      primary: tone(a.primary, b.primary),
      success: tone(a.success, b.success),
      warning: tone(a.warning, b.warning),
      error: tone(a.error, b.error),
      info: tone(a.info, b.info),
      link: tone(a.link, b.link),
      text: c(a.text, b.text),
      textSecondary: c(a.textSecondary, b.textSecondary),
      textTertiary: c(a.textTertiary, b.textTertiary),
      textQuaternary: c(a.textQuaternary, b.textQuaternary),
      onSolid: c(a.onSolid, b.onSolid),
      fill: c(a.fill, b.fill),
      fillSecondary: c(a.fillSecondary, b.fillSecondary),
      fillTertiary: c(a.fillTertiary, b.fillTertiary),
      fillQuaternary: c(a.fillQuaternary, b.fillQuaternary),
      solid: c(a.solid, b.solid),
      solidHover: c(a.solidHover, b.solidHover),
      solidActive: c(a.solidActive, b.solidActive),
      onNeutral: c(a.onNeutral, b.onNeutral),
      layout: c(a.layout, b.layout),
      container: c(a.container, b.container),
      elevated: c(a.elevated, b.elevated),
      spotlight: c(a.spotlight, b.spotlight),
      border: c(a.border, b.border),
      borderSecondary: c(a.borderSecondary, b.borderSecondary),
      split: c(a.split, b.split),
      mask: c(a.mask, b.mask),
      sider: c(a.sider, b.sider),
    );
  }

  List<Object> get _all => [
    brightness,
    isStrong,
    primary,
    success,
    warning,
    error,
    info,
    link,
    text,
    textSecondary,
    textTertiary,
    textQuaternary,
    onSolid,
    fill,
    fillSecondary,
    fillTertiary,
    fillQuaternary,
    solid,
    solidHover,
    solidActive,
    onNeutral,
    layout,
    container,
    elevated,
    spotlight,
    border,
    borderSecondary,
    split,
    mask,
    sider,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AntColors && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('primary', primary.base))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('layout', layout))
      ..add(ColorProperty('container', container));
  }
}
