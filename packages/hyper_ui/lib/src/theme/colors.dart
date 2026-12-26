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
    this._bar,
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
    required this.veil,
    this.switchOn,
    this.isScene = false,
  });

  /// The light look: white cards on a pale grey page.
  static const HyperColors light = HyperColors(
    brightness: Brightness.light,
    page: Color(0xFFF3F3F3),
    card: Color(0xFFFFFFFF),
    sheet: Color(0xFFF3F3F3),
    cardOnSheet: Color(0xFFFFFFFF),
    float: Color(0xFFFFFFFF),
    menu: Color(0xFFFFFFFF),
    chosen: Color(0x14000000),
    held: Color(0x29000000),
    raised: Color(0x94FFFFFF),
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
    label: Color(0xFF8C9DB0),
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
    scrim: Color(0x33000000),
    veil: Color(0x0F000000),
  );

  /// The dark look: dark grey cards on a black page.
  static const HyperColors dark = HyperColors(
    brightness: Brightness.dark,
    page: Color(0xFF000000),
    card: Color(0xFF242424),
    sheet: Color(0xFF242424),
    cardOnSheet: Color(0xFF434343),
    float: Color(0xFF242424),
    menu: Color(0xFF2C2C2C),
    chosen: Color(0x24FFFFFF),
    held: Color(0x42FFFFFF),
    raised: Color(0x99161616),
    fill: Color(0xFF242424),
    fillOnCard: Color(0xFF383838),
    fillOnSheet: Color(0xFF434343),
    button: Color(0xFF2D2D2D),
    buttonOnCard: Color(0xFF434343),
    buttonInk: Color(0xFFD9D9D9),
    // As light a step on a sheet's card as on a page's.
    off: Color(0x33FFFFFF),
    track: Color(0x26FFFFFF),
    knob: Color(0xFFFFFFFF),
    ink: Color(0xFFF2F2F2),
    inkMuted: Color(0x80FFFFFF),
    inkFaint: Color(0x80FFFFFF),
    hint: Color(0x4DFFFFFF),
    inkOff: Color(0xFF6A6A6A),
    label: Color(0xFF787E96),
    mark: Color(0xFF6A6A6A),
    accent: Color(0xFF4788FF),
    switchOn: Color(0xFF277AF7),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFFF4D43),
    success: Color(0xFF35C274),
    warning: Color(0xFFFFB02E),
    rule: Color(0xFF393939),
    grip: Color(0xFF4A4A4A),
    bars: Color(0xFF4A4D53),
    wash: Color(0xFFFFFFFF),
    scrim: Color(0x33000000),
    veil: Color(0x25FFFFFF),
  );

  /// The look on a page with a ground of its own, a picture or a colour: words
  /// are white, and cards, bars and menus are glass tinted with [shade], a deep
  /// colour out of the ground. `HyperScene` puts a page in it.
  factory HyperColors.scene(Color shade) {
    final deep = shade.withValues(alpha: 1);
    Color white(double share) => Color.fromRGBO(255, 255, 255, share);
    Color tint(double share) => deep.withValues(alpha: share);
    return HyperColors(
      brightness: Brightness.dark,
      isScene: true,
      page: deep,
      card: tint(0.32),
      sheet: tint(0.76),
      cardOnSheet: white(0.12),
      float: tint(0.66),
      menu: tint(0.66),
      bar: tint(0.42),
      chosen: white(0.22),
      held: white(0.34),
      raised: tint(0.36),
      fill: white(0.15),
      fillOnCard: white(0.13),
      fillOnSheet: white(0.13),
      button: white(0.17),
      buttonOnCard: white(0.17),
      buttonInk: white(1),
      off: white(0.24),
      track: white(0.2),
      knob: white(1),
      ink: white(1),
      inkMuted: white(0.84),
      inkFaint: white(0.72),
      hint: white(0.72),
      inkOff: white(0.45),
      label: white(0.84),
      mark: white(0.66),
      accent: white(1),
      onAccent: Color.lerp(deep, const Color(0xFF000000), 0.2)!,
      danger: const Color(0xFFFFB3AC),
      success: const Color(0xFF9BEBB4),
      warning: const Color(0xFFFFDC85),
      rule: white(0.16),
      grip: white(0.4),
      bars: white(0.34),
      wash: white(1),
      scrim: const Color(0x4D000000),
      veil: white(0.14),
    );
  }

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

  /// A dialog. One you can see through is glass: its opacity is how much of
  /// what lies behind is covered, as with a menu and a bar.
  final Color float;

  /// A menu, and the note at the foot of a page.
  final Color menu;

  /// The bar with an app's places: the [page]'s own colour, a little of what
  /// passes behind seen through it, unless one is given.
  Color get bar => _bar ?? page.withValues(alpha: isDark ? 0.5 : 0.58);
  final Color? _bar;

  /// The pill under the open place and under the chosen segment, thinly over
  /// what they stand on.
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

  /// A switch that is on, where it is another shade than the [accent]; the
  /// accent itself when null.
  final Color? switchOn;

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

  /// A field, a grey button or a card on glass, laid thinly over it.
  final Color veil;

  /// Whether the page has a ground of its own, on which cards are glass.
  final bool isScene;

  /// Whether this is the dark look.
  bool get isDark => brightness == Brightness.dark;

  /// [accent] where the part that has it can't be used.
  Color get accentOff => fade(accent);

  /// [color] for a part that can't be used: most of it gone into the card.
  Color fade(Color color) => isScene
      ? color.withValues(alpha: color.a * 0.4)
      : Color.lerp(color, card, 0.7)!;

  /// These colours on a page that lies on a picture: dialogs, menus and bars
  /// are glass, and the picture's colours come through. One of your own stays.
  HyperColors get onPicture {
    final own = isDark ? dark : light;
    final (over, list, foot, thin) = isDark
        ? const (
            Color(0x8A323232),
            Color(0x78242424),
            Color(0x8C262626),
            Color(0x23FFFFFF),
          )
        : const (
            Color(0xAEFFFFFF),
            Color(0xAEFFFFFF),
            Color(0x84FFFFFF),
            Color(0x11000000),
          );
    return copyWith(
      float: float == own.float ? over : null,
      menu: menu == own.menu ? list : null,
      bar: _bar ?? foot,
      veil: veil == own.veil ? thin : null,
      buttonInk: !isDark && buttonInk == own.buttonInk
          ? const Color(0xEB000000)
          : null,
    );
  }

  /// These colours for someone who asks their system for more contrast: quiet
  /// words, lines, empty parts and the colours come close to the [ink].
  HyperColors get strong {
    final ground = card.withValues(alpha: 1);
    Color toInk(double share) =>
        Color.lerp(ground, ink.withValues(alpha: 1), share)!;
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
      // In the dark a pale accent takes dark words. It is read on a grey piece
      // as well.
      accent: isDark ? Color.lerp(accent, ink, 0.8) : vivid(accent),
      switchOn: vivid(switchOn ?? accent),
      onAccent: isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
      danger: vivid(danger),
      success: vivid(success),
      warning: vivid(warning),
      buttonOnCard: isDark ? fillOnSheet : null,
      // Nothing shows through a card any more.
      card: isScene ? ground : null,
      sheet: isScene ? ground : null,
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
    Color? switchOn,
    Color? onAccent,
    Color? danger,
    Color? success,
    Color? warning,
    Color? rule,
    Color? grip,
    Color? bars,
    Color? wash,
    Color? scrim,
    Color? veil,
    bool? isScene,
  }) => HyperColors(
    brightness: brightness ?? this.brightness,
    page: page ?? this.page,
    card: card ?? this.card,
    sheet: sheet ?? this.sheet,
    cardOnSheet: cardOnSheet ?? this.cardOnSheet,
    float: float ?? this.float,
    menu: menu ?? this.menu,
    bar: bar ?? _bar,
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
    // A shade of the old accent does not go with a new one.
    switchOn: switchOn ?? (accent == null ? this.switchOn : null),
    onAccent: onAccent ?? this.onAccent,
    danger: danger ?? this.danger,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    rule: rule ?? this.rule,
    grip: grip ?? this.grip,
    bars: bars ?? this.bars,
    wash: wash ?? this.wash,
    scrim: scrim ?? this.scrim,
    veil: veil ?? this.veil,
    isScene: isScene ?? this.isScene,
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
    switchOn ?? accent,
    onAccent,
    danger,
    success,
    warning,
    rule,
    grip,
    bars,
    wash,
    scrim,
    veil,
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
      switchOn: l(a.switchOn ?? a.accent, b.switchOn ?? b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      danger: l(a.danger, b.danger),
      success: l(a.success, b.success),
      warning: l(a.warning, b.warning),
      rule: l(a.rule, b.rule),
      grip: l(a.grip, b.grip),
      bars: l(a.bars, b.bars),
      wash: l(a.wash, b.wash),
      scrim: l(a.scrim, b.scrim),
      veil: l(a.veil, b.veil),
      isScene: t < 0.5 ? a.isScene : b.isScene,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HyperColors &&
      other.brightness == brightness &&
      other.isScene == isScene &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(brightness, isScene, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(FlagProperty('isScene', value: isScene, ifTrue: 'scene'))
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
