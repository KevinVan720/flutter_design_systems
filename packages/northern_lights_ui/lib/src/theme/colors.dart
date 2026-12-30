import 'dart:ui' show Brightness, Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;

/// The colours of Northern Lights without its light: greys, and red, green and
/// yellow for messages.
///
/// ```dart
/// AuroraThemeData.dark().copyWith(
///   colors: AuroraColors.dark.copyWith(ground: const Color(0xFF000000)),
/// )
/// ```
///
/// {@category Theme}
@immutable
class AuroraColors with Diagnosticable {
  /// All colours.
  const AuroraColors({
    required this.brightness,
    required this.ground,
    required this.panel,
    required this.piece,
    required this.raised,
    required this.raisedOver,
    required this.float,
    required this.well,
    required this.tray,
    required this.lit,
    required this.chosen,
    required this.chosenOver,
    required this.track,
    required this.value,
    required this.bar,
    required this.knob,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.inkOff,
    required this.onInk,
    required this.danger,
    required this.success,
    required this.warning,
    required this.rule,
    required this.scrim,
  });

  /// The colours of dark mode.
  static const AuroraColors dark = AuroraColors(
    brightness: Brightness.dark,
    ground: Color(0xFF111111),
    panel: Color(0xFF171717),
    piece: Color(0xFF1C1C1C),
    raised: Color(0xFF262626),
    raisedOver: Color(0xFF2F2F2F),
    float: Color(0xFF202020),
    well: Color(0xFF141414),
    tray: Color(0xFF141414),
    lit: Color(0xFF1D1D1D),
    chosen: Color(0xFF3E3E3E),
    chosenOver: Color(0xFF484848),
    track: Color(0xFF303030),
    value: Color(0xFF8B8B8B),
    bar: Color(0xFF2A2A2A),
    knob: Color(0xFF9A9A9A),
    ink: Color(0xFFEDEDED),
    inkMuted: Color(0xFF9D9D9D),
    inkFaint: Color(0xFF858585),
    inkOff: Color(0xFF606060),
    onInk: Color(0xFF111111),
    danger: Color(0xFFFF9288),
    success: Color(0xFF86D9A5),
    warning: Color(0xFFF0C674),
    rule: Color(0x12FFFFFF),
    scrim: Color(0x8C000000),
  );

  /// The colours of light mode.
  static const AuroraColors light = AuroraColors(
    brightness: Brightness.light,
    ground: Color(0xFFF3F3F2),
    panel: Color(0xFFFAFAFA),
    piece: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    raisedOver: Color(0xFFF4F4F3),
    float: Color(0xFFFFFFFF),
    well: Color(0xFFFFFFFF),
    tray: Color(0xFFEBEBEA),
    lit: Color(0xFFFFFFFF),
    chosen: Color(0xFFDEDEDD),
    chosenOver: Color(0xFFD4D4D3),
    track: Color(0xFFDEDEDE),
    value: Color(0xFF8D8D8D),
    bar: Color(0xFFE4E4E3),
    knob: Color(0xFF858585),
    ink: Color(0xFF171717),
    inkMuted: Color(0xFF5E5E5E),
    inkFaint: Color(0xFF6C6C6C),
    inkOff: Color(0xFF9B9B9B),
    onInk: Color(0xFFFFFFFF),
    danger: Color(0xFFB3261A),
    success: Color(0xFF1C7344),
    warning: Color(0xFF875800),
    rule: Color(0x14000000),
    scrim: Color(0x47000000),
  );

  /// Whether they are for light or dark mode.
  final Brightness brightness;

  /// The background of a page.
  final Color ground;

  /// A card or a section on the page.
  final Color panel;

  /// A surface on a card, such as a row under the mouse.
  final Color piece;

  /// A button, a chosen segment or an avatar.
  final Color raised;

  /// A button that is hovered or pressed.
  final Color raisedOver;

  /// What is above the page, such as a menu, a dialog or a toast.
  final Color float;

  /// A field or an empty checkbox.
  final Color well;

  /// What is behind a group of options.
  final Color tray;

  /// What has light at its edge, such as a main button, a chosen checkbox or a
  /// switch that is on.
  final Color lit;

  /// What is chosen, in an app without light.
  final Color chosen;

  /// [chosen] when it is hovered or pressed.
  final Color chosenOver;

  /// A switch that is off, and what is empty of a slider or a progress bar.
  final Color track;

  /// What is filled of a slider or a progress bar.
  final Color value;

  /// A bar of a chart.
  final Color bar;

  /// The knob of a switch that is off.
  final Color knob;

  /// Text.
  final Color ink;

  /// Text that is less important, such as a second line or a label.
  final Color inkMuted;

  /// A hint in an empty field.
  final Color inkFaint;

  /// Text of something that is disabled.
  final Color inkOff;

  /// Text on a background of [ink].
  final Color onInk;

  /// An error, and an action that deletes something.
  final Color danger;

  /// Something that went well.
  final Color success;

  /// Something to be careful about.
  final Color warning;

  /// A line between rows.
  final Color rule;

  /// What dims the page behind a dialog.
  final Color scrim;

  /// Whether they are for dark mode.
  bool get isDark => brightness == Brightness.dark;

  /// These colours for the system setting for more contrast.
  AuroraColors get strong {
    Color toInk(double share) => Color.lerp(ground, ink, share)!;
    return copyWith(
      track: toInk(0.42),
      value: toInk(0.78),
      bar: toInk(0.42),
      knob: toInk(0.78),
      inkMuted: toInk(0.9),
      inkFaint: toInk(0.76),
      inkOff: toInk(0.6),
      rule: ink.withValues(alpha: 0.5),
      danger: Color.lerp(danger, ink, 0.28),
      success: Color.lerp(success, ink, 0.28),
      warning: Color.lerp(warning, ink, 0.28),
    );
  }

  /// A copy with the given values replaced.
  AuroraColors copyWith({
    Brightness? brightness,
    Color? ground,
    Color? panel,
    Color? piece,
    Color? raised,
    Color? raisedOver,
    Color? float,
    Color? well,
    Color? tray,
    Color? lit,
    Color? chosen,
    Color? chosenOver,
    Color? track,
    Color? value,
    Color? bar,
    Color? knob,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? inkOff,
    Color? onInk,
    Color? danger,
    Color? success,
    Color? warning,
    Color? rule,
    Color? scrim,
  }) => AuroraColors(
    brightness: brightness ?? this.brightness,
    ground: ground ?? this.ground,
    panel: panel ?? this.panel,
    piece: piece ?? this.piece,
    raised: raised ?? this.raised,
    raisedOver: raisedOver ?? this.raisedOver,
    float: float ?? this.float,
    well: well ?? this.well,
    tray: tray ?? this.tray,
    lit: lit ?? this.lit,
    chosen: chosen ?? this.chosen,
    chosenOver: chosenOver ?? this.chosenOver,
    track: track ?? this.track,
    value: value ?? this.value,
    bar: bar ?? this.bar,
    knob: knob ?? this.knob,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    inkOff: inkOff ?? this.inkOff,
    onInk: onInk ?? this.onInk,
    danger: danger ?? this.danger,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    rule: rule ?? this.rule,
    scrim: scrim ?? this.scrim,
  );

  List<Color> get _all => [
    ground,
    panel,
    piece,
    raised,
    raisedOver,
    float,
    well,
    tray,
    lit,
    chosen,
    chosenOver,
    track,
    value,
    bar,
    knob,
    ink,
    inkMuted,
    inkFaint,
    inkOff,
    onInk,
    danger,
    success,
    warning,
    rule,
    scrim,
  ];

  /// Between [a] and [b] at [t].
  static AuroraColors lerp(AuroraColors a, AuroraColors b, double t) {
    if (identical(a, b) || a == b) return a;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return AuroraColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      ground: l(a.ground, b.ground),
      panel: l(a.panel, b.panel),
      piece: l(a.piece, b.piece),
      raised: l(a.raised, b.raised),
      raisedOver: l(a.raisedOver, b.raisedOver),
      float: l(a.float, b.float),
      well: l(a.well, b.well),
      tray: l(a.tray, b.tray),
      lit: l(a.lit, b.lit),
      chosen: l(a.chosen, b.chosen),
      chosenOver: l(a.chosenOver, b.chosenOver),
      track: l(a.track, b.track),
      value: l(a.value, b.value),
      bar: l(a.bar, b.bar),
      knob: l(a.knob, b.knob),
      ink: l(a.ink, b.ink),
      inkMuted: l(a.inkMuted, b.inkMuted),
      inkFaint: l(a.inkFaint, b.inkFaint),
      inkOff: l(a.inkOff, b.inkOff),
      onInk: l(a.onInk, b.onInk),
      danger: l(a.danger, b.danger),
      success: l(a.success, b.success),
      warning: l(a.warning, b.warning),
      rule: l(a.rule, b.rule),
      scrim: l(a.scrim, b.scrim),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AuroraColors &&
      other.brightness == brightness &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('ground', ground))
      ..add(ColorProperty('panel', panel))
      ..add(ColorProperty('raised', raised))
      ..add(ColorProperty('ink', ink));
  }
}

/// What a banner, a badge or a tag means. It decides the colour.
///
/// {@category Theme}
enum AuroraTone {
  /// No special meaning.
  neutral,

  /// Something went well.
  success,

  /// Something to be careful about.
  warning,

  /// Something is wrong, or deletes something.
  danger;

  /// Its colour in [colors], which for [neutral] is that of text.
  Color of(AuroraColors colors) => switch (this) {
    neutral => colors.ink,
    success => colors.success,
    warning => colors.warning,
    danger => colors.danger,
  };
}
