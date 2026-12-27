import 'dart:ui' show Brightness, Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;

/// Backlit's walls, panels, openings and inks. The light is no colour here:
/// its lamps are the theme's `lamps`.
///
/// A page is a [wall]. What can be pressed is a [panel] or a [raised] one in
/// front of it, what is filled is an [open]ing in it, and the main button is
/// the [eclipse]: the darkest thing on the page, in light and dark mode.
///
/// ```dart
/// BacklitThemeData.dark().copyWith(
///   colors: BacklitColors.dark.copyWith(wall: const Color(0xFF161719)),
/// )
/// ```
///
/// {@category Theme}
@immutable
class BacklitColors with Diagnosticable {
  /// Every colour given.
  const BacklitColors({
    required this.brightness,
    required this.wall,
    required this.panel,
    required this.raised,
    required this.raisedOver,
    required this.open,
    required this.rim,
    required this.eclipse,
    required this.eclipseOver,
    required this.knob,
    required this.value,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.inkOff,
    required this.onEclipse,
    required this.onLight,
    required this.onValue,
    required this.danger,
    required this.success,
    required this.warning,
    required this.rule,
    required this.veil,
    required this.scrim,
  });

  /// The dark look.
  static const BacklitColors dark = BacklitColors(
    brightness: Brightness.dark,
    wall: Color(0xFF1B1A1D),
    panel: Color(0xFF28262A),
    raised: Color(0xFF37343A),
    raisedOver: Color(0xFF454148),
    open: Color(0xFF0F0E10),
    rim: Color(0xFF767176),
    eclipse: Color(0xFF060507),
    eclipseOver: Color(0xFF232126),
    knob: Color(0xFF8F8A91),
    value: Color(0xFFD5D0CC),
    ink: Color(0xFFF4F1EE),
    inkMuted: Color(0xFFABA5A9),
    inkFaint: Color(0xFF938D93),
    inkOff: Color(0xFF6E696F),
    onEclipse: Color(0xFFFFFFFF),
    onLight: Color(0xFF1D0F07),
    onValue: Color(0xFF1B1A1D),
    danger: Color(0xFFFF9C8C),
    success: Color(0xFF9BDDB4),
    warning: Color(0xFFF2C879),
    rule: Color(0x12FFFFFF),
    veil: Color(0x57000000),
    scrim: Color(0x99000000),
  );

  /// The light look.
  static const BacklitColors light = BacklitColors(
    brightness: Brightness.light,
    wall: Color(0xFFD6D3CD),
    panel: Color(0xFFF6F4F1),
    raised: Color(0xFFFFFFFF),
    raisedOver: Color(0xFFE9E6E1),
    open: Color(0xFFC8C4BD),
    rim: Color(0xFF757175),
    eclipse: Color(0xFF1B191C),
    eclipseOver: Color(0xFF3B383D),
    knob: Color(0xFFFFFFFF),
    value: Color(0xFF3F3B40),
    ink: Color(0xFF1B191C),
    inkMuted: Color(0xFF544F53),
    inkFaint: Color(0xFF554F53),
    inkOff: Color(0xFF8E888B),
    onEclipse: Color(0xFFFFFFFF),
    onLight: Color(0xFF1D0F07),
    onValue: Color(0xFFFFFFFF),
    danger: Color(0xFFA11F14),
    success: Color(0xFF17603A),
    warning: Color(0xFF6E4700),
    rule: Color(0x171B191C),
    veil: Color(0x1A000000),
    scrim: Color(0x8F000000),
  );

  /// Light or dark.
  final Brightness brightness;

  /// The page, which light falls on.
  final Color wall;

  /// A card, a menu, a dialog.
  final Color panel;

  /// A button, a chosen segment, a place in a sidebar, an avatar.
  final Color raised;

  /// [raised] under a pointer or a press, where there is no light to say it.
  final Color raisedOver;

  /// The dark inside an opening: a field, a track, an empty checkbox.
  final Color open;

  /// The line round a small opening with nothing in it: an empty checkbox, a
  /// switch that is off.
  final Color rim;

  /// The main button.
  final Color eclipse;

  /// [eclipse] under a pointer or a press, where there is no light to say it.
  final Color eclipseOver;

  /// A knob while its switch is off.
  final Color knob;

  /// What fills an opening where there is no light.
  final Color value;

  /// Words.
  final Color ink;

  /// Second lines, labels, what is not chosen.
  final Color inkMuted;

  /// Hints.
  final Color inkFaint;

  /// The words of a part that is off.
  final Color inkOff;

  /// Words on the main button.
  final Color onEclipse;

  /// A tick on an opening full of light.
  final Color onLight;

  /// A tick on an opening filled with [value].
  final Color onValue;

  /// The words that say what is wrong, and those of an action that destroys
  /// something.
  final Color danger;

  /// What went well: an icon, a tag or a state in words.
  final Color success;

  /// What needs a look before it goes wrong.
  final Color warning;

  /// A line between rows.
  final Color rule;

  /// What dims the page under a menu.
  final Color veil;

  /// What dims the page under a dialog.
  final Color scrim;

  /// Whether this is the dark look.
  bool get isDark => brightness == Brightness.dark;

  /// These colours for someone who asks their system for more contrast: second
  /// lines, hints and lines come close to the [ink], and the colours that say
  /// something go part of the way. [BacklitTheme] uses them by itself.
  BacklitColors get strong {
    Color toInk(Color color, double share) => Color.lerp(color, ink, share)!;
    return copyWith(
      rim: toInk(rim, 0.5),
      knob: isDark ? toInk(knob, 0.5) : null,
      inkMuted: toInk(inkMuted, 0.7),
      inkFaint: toInk(inkFaint, 0.7),
      inkOff: toInk(inkOff, 0.5),
      danger: toInk(danger, 0.55),
      success: toInk(success, 0.55),
      warning: toInk(warning, 0.55),
      rule: ink.withValues(alpha: 0.5),
    );
  }

  /// A copy with the colours given changed.
  BacklitColors copyWith({
    Brightness? brightness,
    Color? wall,
    Color? panel,
    Color? raised,
    Color? raisedOver,
    Color? open,
    Color? rim,
    Color? eclipse,
    Color? eclipseOver,
    Color? knob,
    Color? value,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? inkOff,
    Color? onEclipse,
    Color? onLight,
    Color? onValue,
    Color? danger,
    Color? success,
    Color? warning,
    Color? rule,
    Color? veil,
    Color? scrim,
  }) => BacklitColors(
    brightness: brightness ?? this.brightness,
    wall: wall ?? this.wall,
    panel: panel ?? this.panel,
    raised: raised ?? this.raised,
    raisedOver: raisedOver ?? this.raisedOver,
    open: open ?? this.open,
    rim: rim ?? this.rim,
    eclipse: eclipse ?? this.eclipse,
    eclipseOver: eclipseOver ?? this.eclipseOver,
    knob: knob ?? this.knob,
    value: value ?? this.value,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    inkOff: inkOff ?? this.inkOff,
    onEclipse: onEclipse ?? this.onEclipse,
    onLight: onLight ?? this.onLight,
    onValue: onValue ?? this.onValue,
    danger: danger ?? this.danger,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    rule: rule ?? this.rule,
    veil: veil ?? this.veil,
    scrim: scrim ?? this.scrim,
  );

  List<Color> get _all => [
    wall,
    panel,
    raised,
    raisedOver,
    open,
    rim,
    eclipse,
    eclipseOver,
    knob,
    value,
    ink,
    inkMuted,
    inkFaint,
    inkOff,
    onEclipse,
    onLight,
    onValue,
    danger,
    success,
    warning,
    rule,
    veil,
    scrim,
  ];

  /// Between [a] and [b].
  static BacklitColors lerp(BacklitColors a, BacklitColors b, double t) {
    if (identical(a, b) || a == b) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return BacklitColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      wall: c(a.wall, b.wall),
      panel: c(a.panel, b.panel),
      raised: c(a.raised, b.raised),
      raisedOver: c(a.raisedOver, b.raisedOver),
      open: c(a.open, b.open),
      rim: c(a.rim, b.rim),
      eclipse: c(a.eclipse, b.eclipse),
      eclipseOver: c(a.eclipseOver, b.eclipseOver),
      knob: c(a.knob, b.knob),
      value: c(a.value, b.value),
      ink: c(a.ink, b.ink),
      inkMuted: c(a.inkMuted, b.inkMuted),
      inkFaint: c(a.inkFaint, b.inkFaint),
      inkOff: c(a.inkOff, b.inkOff),
      onEclipse: c(a.onEclipse, b.onEclipse),
      onLight: c(a.onLight, b.onLight),
      onValue: c(a.onValue, b.onValue),
      danger: c(a.danger, b.danger),
      success: c(a.success, b.success),
      warning: c(a.warning, b.warning),
      rule: c(a.rule, b.rule),
      veil: c(a.veil, b.veil),
      scrim: c(a.scrim, b.scrim),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BacklitColors &&
      other.brightness == brightness &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('wall', wall))
      ..add(ColorProperty('panel', panel))
      ..add(ColorProperty('ink', ink));
  }
}

/// What a banner, a badge or a tag says about its words.
///
/// {@category Theme}
enum BacklitTone {
  /// Nothing more: the walls and the ink.
  neutral,

  /// It went well.
  success,

  /// It needs a look.
  warning,

  /// It is wrong, or destroys something.
  danger;

  /// Its colour among [colors]; the ink for [neutral].
  Color of(BacklitColors colors) => switch (this) {
    neutral => colors.ink,
    success => colors.success,
    warning => colors.warning,
    danger => colors.danger,
  };
}
