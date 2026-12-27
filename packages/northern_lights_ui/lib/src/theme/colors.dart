import 'dart:ui' show Brightness, Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;

/// Northern Lights' greys, inks and its one warning colour.
///
/// The greys are neutral, without a tint: a coloured grey takes the life out
/// of the light that stands on it. In the dark look the page is the darkest and each
/// step up is a little lighter; in the light one the page is a pale grey and pieces are
/// white, so that colours lie on them as pigment.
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
  /// Every colour given.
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

  /// The greys of the dark look.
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

  /// The greys of the light look.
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

  /// Light or dark.
  final Brightness brightness;

  /// The page.
  final Color ground;

  /// A card or a section on the page.
  final Color panel;

  /// A piece on a panel: a composer, a row under the pointer.
  final Color piece;

  /// A button, a chosen segment, an avatar.
  final Color raised;

  /// A button under a pointer or a press.
  final Color raisedOver;

  /// What stands over the page: a menu, a dialog, a toast.
  final Color float;

  /// What takes something in: a field, an empty box.
  final Color well;

  /// What a row of choices stands in, under the chosen one.
  final Color tray;

  /// The face of what is lit from below: the main button, a checked box, a
  /// switch that is on. Dark in the dark look, so that the colours show.
  final Color lit;

  /// What is chosen, where there is no light: a face a step brighter than
  /// its neighbours in the dark look, a step darker in the light one.
  final Color chosen;

  /// [chosen] under a pointer or a press.
  final Color chosenOver;

  /// A switch that is off, the empty part of a slider or a progress bar.
  final Color track;

  /// The full part of a slider or a progress bar under its colours.
  final Color value;

  /// A column of a chart.
  final Color bar;

  /// The knob of a switch that is off.
  final Color knob;

  /// Words.
  final Color ink;

  /// Second lines, labels, what is not chosen.
  final Color inkMuted;

  /// Hints.
  final Color inkFaint;

  /// The words of a part that is off.
  final Color inkOff;

  /// Words on a face filled with [ink].
  final Color onInk;

  /// The words that say what is wrong, and those of an action that destroys
  /// something.
  final Color danger;

  /// What went well: an icon, a tag or a state in words.
  final Color success;

  /// What needs a look before it goes wrong.
  final Color warning;

  /// A line between rows.
  final Color rule;

  /// What dims the page under a dialog.
  final Color scrim;

  /// Whether these are the greys of the dark look.
  bool get isDark => brightness == Brightness.dark;

  /// These colours for someone who asks their system for more contrast: second
  /// lines, hints, lines and what is wrong come close to the [ink].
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

  /// A copy with the colours given changed.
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

  /// Between [a] and [b].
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

/// What a banner, a badge or a tag says about its words.
///
/// {@category Theme}
enum AuroraTone {
  /// Nothing more: the greys and the ink.
  neutral,

  /// It went well.
  success,

  /// It needs a look.
  warning,

  /// It is wrong, or destroys something.
  danger;

  /// Its colour among [colors]; the ink for [neutral].
  Color of(AuroraColors colors) => switch (this) {
    neutral => colors.ink,
    success => colors.success,
    warning => colors.warning,
    danger => colors.danger,
  };
}
