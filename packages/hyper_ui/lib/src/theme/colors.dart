import 'dart:ui' show Brightness, Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;

/// Hyper's greys, its one accent and the colours that say something.
///
/// ```dart
/// HyperThemeData.light().copyWith(
///   colors: HyperColors.light.copyWith(page: const Color(0xFFFFFFFF)),
/// )
/// ```
///
/// {@category Theme}
@immutable
class HyperColors with Diagnosticable {
  /// Every colour given.
  const HyperColors({
    required this.brightness,
    required this.page,
    required this.card,
    required this.sheet,
    required this.cardOnSheet,
    required this.float,
    required this.menu,
    required this.bar,
    required this.chosen,
    required this.held,
    required this.raised,
    required this.fill,
    required this.fillOnCard,
    required this.fillOnSheet,
    required this.button,
    required this.buttonOnCard,
    required this.buttonInk,
    required this.off,
    required this.track,
    required this.knob,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.hint,
    required this.inkOff,
    required this.label,
    required this.mark,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.success,
    required this.warning,
    required this.rule,
    required this.grip,
    required this.bars,
    required this.wash,
    required this.scrim,
  });

  /// The light look: white cards on a pale grey page.
  static const HyperColors light = HyperColors(
    brightness: Brightness.light,
    page: Color(0xFFF3F3F3),
    card: Color(0xFFFFFFFF),
    sheet: Color(0xFFF7F7F7),
    cardOnSheet: Color(0xFFFFFFFF),
    float: Color(0xFFFFFFFF),
    menu: Color(0xF7FFFFFF),
    bar: Color(0xEDFCFCFC),
    chosen: Color(0xFFEBEBEB),
    held: Color(0xFFDCDCDE),
    raised: Color(0xFFFBFBFB),
    fill: Color(0xFFE5E5E5),
    fillOnCard: Color(0xFFF0F0F0),
    fillOnSheet: Color(0xFFE8E8E8),
    button: Color(0xFFE5E5E5),
    buttonOnCard: Color(0xFFF0F0F0),
    buttonInk: Color(0xFF2E2E2E),
    off: Color(0xFFE5E5E5),
    track: Color(0xFFF0F0F0),
    knob: Color(0xFFFFFFFF),
    ink: Color(0xFF000000),
    inkMuted: Color(0xFF666666),
    inkFaint: Color(0xFF999999),
    hint: Color(0xFF9A9A9A),
    inkOff: Color(0xFFB2B2B2),
    label: Color(0xFF8897A5),
    mark: Color(0xFFB2B2B2),
    accent: Color(0xFF3482FF),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFE94634),
    success: Color(0xFF1E9E54),
    warning: Color(0xFFB86E00),
    rule: Color(0xFFE5E5E5),
    grip: Color(0xFFDEDEDE),
    bars: Color(0xFFDFE3EA),
    wash: Color(0xFF000000),
    scrim: Color(0x4D000000),
  );

  /// The dark look: dark grey cards on a black page.
  static const HyperColors dark = HyperColors(
    brightness: Brightness.dark,
    page: Color(0xFF000000),
    card: Color(0xFF242424),
    sheet: Color(0xFF1C1C1C),
    cardOnSheet: Color(0xFF292929),
    float: Color(0xFF242424),
    menu: Color(0xFA2B2B2D),
    bar: Color(0xF0262628),
    chosen: Color(0xFF404042),
    held: Color(0xFF505053),
    raised: Color(0xFF2A2A2C),
    fill: Color(0xFF292929),
    fillOnCard: Color(0xFF383838),
    fillOnSheet: Color(0xFF333333),
    button: Color(0xFF2D2D2D),
    buttonOnCard: Color(0xFF434343),
    buttonInk: Color(0xFFD9D9D9),
    off: Color(0xFF505050),
    track: Color(0x26FFFFFF),
    knob: Color(0xFFFFFFFF),
    ink: Color(0xFFF2F2F2),
    inkMuted: Color(0x80FFFFFF),
    inkFaint: Color(0x66FFFFFF),
    hint: Color(0xFF808080),
    inkOff: Color(0xFF6A6A6A),
    label: Color(0xFF7A8590),
    mark: Color(0xFF6A6A6A),
    accent: Color(0xFF277AF7),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFFF4D43),
    success: Color(0xFF35C274),
    warning: Color(0xFFFFB02E),
    rule: Color(0xFF393939),
    grip: Color(0xFF4A4A4A),
    bars: Color(0xFF4A4D53),
    wash: Color(0xFFFFFFFF),
    scrim: Color(0x99000000),
  );

  /// Light or dark.
  final Brightness brightness;

  /// The page under cards.
  final Color page;

  /// A card or a group of rows on the page.
  final Color card;

  /// A sheet; the cards on it are [card].
  final Color sheet;

  /// A card or a group of rows on a sheet.
  final Color cardOnSheet;

  /// A dialog.
  final Color float;

  /// A menu, and the note at the foot of a page.
  final Color menu;

  /// The bar with an app's places.
  final Color bar;

  /// The pill under the open place, and under the chosen segment.
  final Color chosen;

  /// That pill while a finger carries it.
  final Color held;

  /// A round button on a page that has scrolled, and the list at a wide window's side.
  final Color raised;

  /// A field or a grey button on the page.
  final Color fill;

  /// The same on a card or in a dialog.
  final Color fillOnCard;

  /// The same on a sheet.
  final Color fillOnSheet;

  /// A grey button on the page.
  final Color button;

  /// A grey button on a card or in a dialog.
  final Color buttonOnCard;

  /// The words of a grey button.
  final Color buttonInk;

  /// A switch, a box or a ring that is off.
  final Color off;

  /// The empty part of a slider or a progress bar.
  final Color track;

  /// The knob of a switch and a slider.
  final Color knob;

  /// Words.
  final Color ink;

  /// Second lines.
  final Color inkMuted;

  /// A value at the end of a row.
  final Color inkFaint;

  /// The words in an empty field.
  final Color hint;

  /// The words of a part that is off.
  final Color inkOff;

  /// The name over a group of rows.
  final Color label;

  /// The arrow at the end of a row.
  final Color mark;

  /// What is on, what is chosen and the main action.
  final Color accent;

  /// Words and icons on [accent].
  final Color onAccent;

  /// What is wrong, and an action that destroys something.
  final Color danger;

  /// What went well.
  final Color success;

  /// What needs a look before it goes wrong.
  final Color warning;

  /// A line between things that stand side by side.
  final Color rule;

  /// The grip at the top of a sheet.
  final Color grip;

  /// The bars of a chart that are not picked.
  final Color bars;

  /// What is laid thinly over a part that is pressed.
  final Color wash;

  /// What dims the page under a dialog or a sheet.
  final Color scrim;

  /// Whether this is the dark look.
  bool get isDark => brightness == Brightness.dark;

  /// [accent] where the part that has it can't be used.
  Color get accentOff => fade(accent);

  /// [color] for a part that can't be used: most of it gone into the card.
  Color fade(Color color) => Color.lerp(color, card, 0.7)!;

  /// These colours for someone who asks their system for more contrast: quiet
  /// words, lines, empty parts and the colours come close to the [ink].
  HyperColors get strong {
    Color toInk(double share) =>
        Color.lerp(card, ink.withValues(alpha: 1), share)!;
    Color vivid(Color color) => Color.lerp(color, ink, isDark ? 0.6 : 0.54)!;
    return copyWith(
      inkMuted: toInk(0.9),
      inkFaint: toInk(0.84),
      hint: toInk(0.78),
      inkOff: toInk(0.6),
      label: toInk(0.84),
      mark: toInk(0.78),
      off: toInk(0.55),
      track: toInk(0.42),
      rule: toInk(0.5),
      bars: toInk(0.5),
      // In the dark a pale accent takes dark words.
      accent: vivid(accent),
      onAccent: isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
      danger: vivid(danger),
      success: vivid(success),
      warning: vivid(warning),
      buttonOnCard: isDark ? fillOnSheet : null,
      // The words on it are lighter, so what is chosen gets darker.
      chosen: isDark ? Color.lerp(chosen, const Color(0xFF000000), 0.26) : null,
    );
  }

  /// A copy with the colours given changed.
  HyperColors copyWith({
    Brightness? brightness,
    Color? page,
    Color? card,
    Color? sheet,
    Color? cardOnSheet,
    Color? float,
    Color? menu,
    Color? bar,
    Color? chosen,
    Color? held,
    Color? raised,
    Color? fill,
    Color? fillOnCard,
    Color? fillOnSheet,
    Color? button,
    Color? buttonOnCard,
    Color? buttonInk,
    Color? off,
    Color? track,
    Color? knob,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? hint,
    Color? inkOff,
    Color? label,
    Color? mark,
    Color? accent,
    Color? onAccent,
    Color? danger,
    Color? success,
    Color? warning,
    Color? rule,
    Color? grip,
    Color? bars,
    Color? wash,
    Color? scrim,
  }) => HyperColors(
    brightness: brightness ?? this.brightness,
    page: page ?? this.page,
    card: card ?? this.card,
    sheet: sheet ?? this.sheet,
    cardOnSheet: cardOnSheet ?? this.cardOnSheet,
    float: float ?? this.float,
    menu: menu ?? this.menu,
    bar: bar ?? this.bar,
    chosen: chosen ?? this.chosen,
    held: held ?? this.held,
    raised: raised ?? this.raised,
    fill: fill ?? this.fill,
    fillOnCard: fillOnCard ?? this.fillOnCard,
    fillOnSheet: fillOnSheet ?? this.fillOnSheet,
    button: button ?? this.button,
    buttonOnCard: buttonOnCard ?? this.buttonOnCard,
    buttonInk: buttonInk ?? this.buttonInk,
    off: off ?? this.off,
    track: track ?? this.track,
    knob: knob ?? this.knob,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    hint: hint ?? this.hint,
    inkOff: inkOff ?? this.inkOff,
    label: label ?? this.label,
    mark: mark ?? this.mark,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    danger: danger ?? this.danger,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    rule: rule ?? this.rule,
    grip: grip ?? this.grip,
    bars: bars ?? this.bars,
    wash: wash ?? this.wash,
    scrim: scrim ?? this.scrim,
  );

  List<Color> get _all => [
    page,
    card,
    sheet,
    cardOnSheet,
    float,
    menu,
    bar,
    chosen,
    held,
    raised,
    fill,
    fillOnCard,
    fillOnSheet,
    button,
    buttonOnCard,
    buttonInk,
    off,
    track,
    knob,
    ink,
    inkMuted,
    inkFaint,
    hint,
    inkOff,
    label,
    mark,
    accent,
    onAccent,
    danger,
    success,
    warning,
    rule,
    grip,
    bars,
    wash,
    scrim,
  ];

  /// Between [a] and [b].
  static HyperColors lerp(HyperColors a, HyperColors b, double t) {
    if (identical(a, b) || a == b) return a;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return HyperColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      page: l(a.page, b.page),
      card: l(a.card, b.card),
      sheet: l(a.sheet, b.sheet),
      cardOnSheet: l(a.cardOnSheet, b.cardOnSheet),
      float: l(a.float, b.float),
      menu: l(a.menu, b.menu),
      bar: l(a.bar, b.bar),
      chosen: l(a.chosen, b.chosen),
      held: l(a.held, b.held),
      raised: l(a.raised, b.raised),
      fill: l(a.fill, b.fill),
      fillOnCard: l(a.fillOnCard, b.fillOnCard),
      fillOnSheet: l(a.fillOnSheet, b.fillOnSheet),
      button: l(a.button, b.button),
      buttonOnCard: l(a.buttonOnCard, b.buttonOnCard),
      buttonInk: l(a.buttonInk, b.buttonInk),
      off: l(a.off, b.off),
      track: l(a.track, b.track),
      knob: l(a.knob, b.knob),
      ink: l(a.ink, b.ink),
      inkMuted: l(a.inkMuted, b.inkMuted),
      inkFaint: l(a.inkFaint, b.inkFaint),
      hint: l(a.hint, b.hint),
      inkOff: l(a.inkOff, b.inkOff),
      label: l(a.label, b.label),
      mark: l(a.mark, b.mark),
      accent: l(a.accent, b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      danger: l(a.danger, b.danger),
      success: l(a.success, b.success),
      warning: l(a.warning, b.warning),
      rule: l(a.rule, b.rule),
      grip: l(a.grip, b.grip),
      bars: l(a.bars, b.bars),
      wash: l(a.wash, b.wash),
      scrim: l(a.scrim, b.scrim),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HyperColors &&
      other.brightness == brightness &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('page', page))
      ..add(ColorProperty('card', card))
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('accent', accent));
  }
}

/// What a banner, a badge or a tag says about its words.
///
/// {@category Theme}
enum HyperTone {
  /// Nothing more: the greys and the ink.
  neutral,

  /// It is what the page is about.
  accent,

  /// It went well.
  success,

  /// It needs a look.
  warning,

  /// It is wrong, or destroys something.
  danger;

  /// Its colour among [colors]; the ink for [neutral].
  Color of(HyperColors colors) => switch (this) {
    neutral => colors.ink,
    accent => colors.accent,
    success => colors.success,
    warning => colors.warning,
    danger => colors.danger,
  };
}
