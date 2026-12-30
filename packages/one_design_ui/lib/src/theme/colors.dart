import 'dart:math' as math;
import 'dart:ui' show Brightness, Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty, HSLColor;

/// The colours of One UI: greys, with one [accent] and a few colours that have
/// a meaning, such as [danger].
///
/// ```dart
/// OneThemeData.light(
///   colors: OneColors.light.copyWith(page: const Color(0xFFFFFFFF)),
/// )
/// ```
///
/// {@category Theme}
@immutable
class OneColors with Diagnosticable {
  /// All colours.
  const OneColors({
    required this.brightness,
    required this.page,
    required this.card,
    required this.sheet,
    required this.cardOnSheet,
    required this.side,
    required this.float,
    required this.menu,
    required this.bar,
    required this.field,
    required this.chosen,
    required this.fill,
    required this.fillOnSheet,
    required this.segments,
    required this.segment,
    required this.onSegment,
    required this.tint,
    required this.toast,
    required this.onToast,
    required this.cell,
    required this.off,
    required this.track,
    required this.knob,
    required this.thumb,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.hint,
    required this.inkOff,
    required this.accent,
    required this.onAccent,
    required this.accentInk,
    required this.danger,
    required this.success,
    required this.warning,
    required this.sunday,
    required this.badge,
    required this.rule,
    required this.split,
    required this.dots,
    required this.outline,
    required this.grip,
    required this.wash,
    required this.scrim,
  });

  /// Colours made from one [accent], as a phone makes them from its wallpaper.
  /// With [page] the page, the groups and the greys get a little of it too.
  ///
  /// ```dart
  /// OneThemeData.light(colors: OneColors.from(const Color(0xFF8A6D3B)))
  /// ```
  factory OneColors.from(
    Color color, {
    Brightness brightness = Brightness.light,
    bool page = false,
  }) {
    final dark = brightness == Brightness.dark;
    final base = dark ? OneColors.dark : light;
    final hsl = HSLColor.fromColor(color);
    // As strong as the look's own blue, whatever the hue.
    final accent = _toned(hsl, dark ? 0.26 : 0.2);
    final own = base.copyWith(
      accent: accent,
      accentInk: inkOf(accent, brightness: brightness),
      onAccent: const Color(0xFFFFFFFF),
      tint: Color.lerp(base.card, accent, dark ? 0.16 : 0.12),
    );
    if (!page) return own;
    Color breath(Color grey, double share) => Color.lerp(grey, accent, share)!;
    return own.copyWith(
      page: dark ? base.page : breath(base.page, 0.05),
      card: breath(base.card, dark ? 0.05 : 0.015),
      sheet: breath(base.sheet, dark ? 0.05 : 0.04),
      cardOnSheet: breath(base.cardOnSheet, dark ? 0.06 : 0.015),
      side: breath(base.side, dark ? 0.05 : 0.04),
      float: breath(base.float, dark ? 0.06 : 0.04),
      menu: breath(base.menu, dark ? 0.06 : 0.02),
      bar: breath(base.bar, dark ? 0.06 : 0.02),
      field: breath(base.field, dark ? 0.06 : 0.02),
      chosen: breath(base.chosen, 0.1),
      fill: breath(base.fill, 0.1),
      fillOnSheet: breath(base.fillOnSheet, 0.1),
      cell: breath(base.cell, 0.04),
      segments: breath(base.segments, 0.06),
      segment: breath(base.segment, 0.1),
      track: breath(base.track, 0.1),
      rule: breath(base.rule, 0.06),
    );
  }

  /// [accent] for text on a card: darker in light mode and lighter in dark
  /// mode, until it can be read.
  static Color inkOf(Color accent, {Brightness brightness = Brightness.light}) {
    final dark = brightness == Brightness.dark;
    if (accent == light.accent) {
      return (dark ? OneColors.dark : light).accentInk;
    }
    final to = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final ground = (dark ? OneColors.dark : light).card.computeLuminance();
    var share = dark ? 0.33 : 0.25;
    while (share < 1) {
      final ink = Color.lerp(accent, to, share)!;
      final own = ink.computeLuminance();
      final reads =
          (math.max(own, ground) + 0.05) / (math.min(own, ground) + 0.05);
      if (reads >= 5) return ink;
      share += 0.06;
    }
    return to;
  }

  static Color _toned(HSLColor hsl, double luminance) {
    final strong = hsl.withSaturation(hsl.saturation.clamp(0.0, 0.8));
    var low = 0.0, high = 1.0;
    for (var i = 0; i < 16; i++) {
      final middle = (low + high) / 2;
      final at = strong.withLightness(middle).toColor().computeLuminance();
      if (at < luminance) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return strong.withLightness((low + high) / 2).toColor();
  }

  /// The colours of light mode.
  static const OneColors light = OneColors(
    brightness: Brightness.light,
    page: Color(0xFFF3F3F5),
    card: Color(0xFFFCFCFE),
    sheet: Color(0xFFF6F6F7),
    cardOnSheet: Color(0xFFFCFCFE),
    side: Color(0xFFF6F6F7),
    float: Color(0xFFFCFCFE),
    menu: Color(0xFFFDFDFE),
    bar: Color(0xFFFBFBFC),
    field: Color(0xFFF8F8F8),
    chosen: Color(0xFFE3E3E6),
    fill: Color(0xFFE4E4E6),
    fillOnSheet: Color(0xFFDCDCDF),
    segments: Color(0xFFF0F0F2),
    segment: Color(0xFFD3D3D5),
    onSegment: Color(0xFF000000),
    tint: Color(0xFFE5EAF6),
    toast: Color(0xFF747378),
    onToast: Color(0xFFFFFFFF),
    cell: Color(0xFFF6F6F8),
    off: Color(0xFFA3A2A7),
    track: Color(0xFFE5E5E8),
    knob: Color(0xFFFFFFFF),
    thumb: Color(0xFFFCFCFE),
    ink: Color(0xFF000000),
    inkSoft: Color(0xFF5C5C5F),
    inkMuted: Color(0xFF6F6F72),
    hint: Color(0xFF77777A),
    inkOff: Color(0xFFA1A1A3),
    accent: Color(0xFF387AFF),
    onAccent: Color(0xFFFFFFFF),
    accentInk: Color(0xFF2A5FCA),
    danger: Color(0xFFD3412C),
    success: Color(0xFF1C8A4B),
    warning: Color(0xFFA35E00),
    sunday: Color(0xFFC8433A),
    badge: Color(0xFFE85A1A),
    rule: Color(0xFFE3E3E5),
    split: Color(0xFFC7C7C9),
    dots: Color(0xFFA4A4A8),
    outline: Color(0xFFC9C9CD),
    grip: Color(0xFFC9C9CD),
    wash: Color(0x1F000000),
    scrim: Color(0x30000000),
  );

  /// The colours of dark mode.
  static const OneColors dark = OneColors(
    brightness: Brightness.dark,
    page: Color(0xFF000000),
    card: Color(0xFF171719),
    sheet: Color(0xFF1B1B1C),
    cardOnSheet: Color(0xFF262628),
    side: Color(0xFF1B1B1C),
    float: Color(0xFF2F2F31),
    menu: Color(0xFF303031),
    bar: Color(0xFF282829),
    field: Color(0xFF242425),
    chosen: Color(0xFF343434),
    fill: Color(0xFF39393B),
    fillOnSheet: Color(0xFF424244),
    segments: Color(0xFF262628),
    segment: Color(0xFF4A4A4D),
    onSegment: Color(0xFFFCFCFE),
    tint: Color(0xFF0B1427),
    toast: Color(0xFF4A4A4C),
    onToast: Color(0xFFFFFFFF),
    cell: Color(0xFF101011),
    off: Color(0xFF636267),
    track: Color(0xFF3A3A3C),
    knob: Color(0xFFFFFFFF),
    thumb: Color(0xFF000000),
    ink: Color(0xFFFCFCFE),
    inkSoft: Color(0xFFB4B4B6),
    inkMuted: Color(0xFFA5A5A7),
    hint: Color(0xFFA5A5A7),
    inkOff: Color(0xFF6B6B6D),
    accent: Color(0xFF387AFF),
    onAccent: Color(0xFFFFFFFF),
    accentInk: Color(0xFF7AA2FF),
    danger: Color(0xFFFF7A66),
    success: Color(0xFF5CCB8A),
    warning: Color(0xFFFFB84D),
    sunday: Color(0xFFFF7568),
    badge: Color(0xFFE85A1A),
    rule: Color(0xFF38383A),
    split: Color(0xFF55555A),
    dots: Color(0xFF6D6D70),
    outline: Color(0xFF5A5A5D),
    grip: Color(0xFF55555A),
    wash: Color(0x1AFFFFFF),
    scrim: Color(0xA6000000),
  );

  /// Whether they are for light or dark mode.
  final Brightness brightness;

  /// The background of a page.
  final Color page;

  /// A card or a group of rows on the page.
  final Color card;

  /// A sheet; the cards on it have the colour [cardOnSheet].
  final Color sheet;

  /// A card or a group of rows on a sheet.
  final Color cardOnSheet;

  /// A side sheet.
  final Color side;

  /// A dialog.
  final Color float;

  /// A menu, a popover and a tooltip.
  final Color menu;

  /// What is above a page: the navigation bar of a phone, the round button
  /// beside it, and the buttons at the top once the page has scrolled.
  final Color bar;

  /// A text field above the bottom of a page.
  final Color field;

  /// The open destination in a sidebar, and a chosen row.
  final Color chosen;

  /// A grey button, a chosen tab, and the background of segments.
  final Color fill;

  /// The same on a sheet or in a dialog.
  final Color fillOnSheet;

  /// The bar behind a few segments on a card.
  final Color segments;

  /// The chosen one of these segments.
  final Color segment;

  /// Text on [segment].
  final Color onSegment;

  /// A card that leads to other pages, for your own. No component uses it.
  final Color tint;

  /// A toast.
  final Color toast;

  /// Text on [toast].
  final Color onToast;

  /// A day in a calendar.
  final Color cell;

  /// A switch that is off, the ring of a checkbox or a radio button, and the
  /// line of a field.
  final Color off;

  /// The empty part of a slider or a progress bar.
  final Color track;

  /// The knob of a switch.
  final Color knob;

  /// The middle of a slider's knob, which has a ring in the accent colour.
  final Color thumb;

  /// Text.
  final Color ink;

  /// The line below a large title, and text that is a little less important.
  final Color inkSoft;

  /// Text that is less important, such as a second line, the title of a group
  /// or a value at the end of a row.
  final Color inkMuted;

  /// The hint in an empty field.
  final Color hint;

  /// Text of something that is disabled.
  final Color inkOff;

  /// The accent colour: what is on, what is chosen, and the main button.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// Text in the accent colour, such as what is chosen for a setting.
  final Color accentInk;

  /// An error, and an action that deletes something.
  final Color danger;

  /// Something that went well.
  final Color success;

  /// Something to be careful about.
  final Color warning;

  /// Sundays in a calendar.
  final Color sunday;

  /// The number on the icon of a destination.
  final Color badge;

  /// The line between two rows.
  final Color rule;

  /// The short line before a switch and between the buttons of a dialog.
  final Color split;

  /// The dotted line after a title and in a menu.
  final Color dots;

  /// The outline of a grey button above a page.
  final Color outline;

  /// The handle at the top of a sheet.
  final Color grip;

  /// The colour that is laid over a component when it is pressed, and half as
  /// strongly when it is hovered.
  final Color wash;

  /// What dims the page behind a dialog or a sheet.
  final Color scrim;

  /// Whether it is a dark theme.
  bool get isDark => brightness == Brightness.dark;

  /// [color] for something that is disabled.
  Color fade(Color color) => Color.lerp(color, card, 0.6)!;

  /// These colours for the system setting for more contrast.
  OneColors get strong {
    Color toInk(double share) => Color.lerp(card, ink, share)!;
    Color vivid(Color color) => Color.lerp(color, ink, isDark ? 0.62 : 0.48)!;
    return copyWith(
      inkSoft: toInk(0.9),
      inkMuted: toInk(0.88),
      hint: toInk(0.84),
      inkOff: toInk(0.6),
      off: toInk(0.62),
      track: toInk(0.42),
      rule: toInk(0.5),
      split: toInk(0.6),
      dots: toInk(0.6),
      outline: toInk(0.6),
      // In the dark a pale accent takes black words.
      accent: isDark ? Color.lerp(accent, ink, 0.76) : vivid(accent),
      onAccent: isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
      accentInk: vivid(accentInk),
      danger: vivid(danger),
      success: vivid(success),
      warning: vivid(warning),
      sunday: vivid(sunday),
      // White words stand on it in both looks.
      badge: Color.lerp(badge, const Color(0xFF000000), 0.42),
    );
  }

  /// A copy with the given values replaced.
  OneColors copyWith({
    Brightness? brightness,
    Color? page,
    Color? card,
    Color? sheet,
    Color? cardOnSheet,
    Color? side,
    Color? float,
    Color? menu,
    Color? bar,
    Color? field,
    Color? chosen,
    Color? fill,
    Color? fillOnSheet,
    Color? segments,
    Color? segment,
    Color? onSegment,
    Color? tint,
    Color? toast,
    Color? onToast,
    Color? cell,
    Color? off,
    Color? track,
    Color? knob,
    Color? thumb,
    Color? ink,
    Color? inkSoft,
    Color? inkMuted,
    Color? hint,
    Color? inkOff,
    Color? accent,
    Color? onAccent,
    Color? accentInk,
    Color? danger,
    Color? success,
    Color? warning,
    Color? sunday,
    Color? badge,
    Color? rule,
    Color? split,
    Color? dots,
    Color? outline,
    Color? grip,
    Color? wash,
    Color? scrim,
  }) => OneColors(
    brightness: brightness ?? this.brightness,
    page: page ?? this.page,
    card: card ?? this.card,
    sheet: sheet ?? this.sheet,
    cardOnSheet: cardOnSheet ?? this.cardOnSheet,
    side: side ?? this.side,
    float: float ?? this.float,
    menu: menu ?? this.menu,
    bar: bar ?? this.bar,
    field: field ?? this.field,
    chosen: chosen ?? this.chosen,
    fill: fill ?? this.fill,
    fillOnSheet: fillOnSheet ?? this.fillOnSheet,
    segments: segments ?? this.segments,
    segment: segment ?? this.segment,
    onSegment: onSegment ?? this.onSegment,
    tint: tint ?? this.tint,
    toast: toast ?? this.toast,
    onToast: onToast ?? this.onToast,
    cell: cell ?? this.cell,
    off: off ?? this.off,
    track: track ?? this.track,
    knob: knob ?? this.knob,
    thumb: thumb ?? this.thumb,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    inkMuted: inkMuted ?? this.inkMuted,
    hint: hint ?? this.hint,
    inkOff: inkOff ?? this.inkOff,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentInk: accentInk ?? this.accentInk,
    danger: danger ?? this.danger,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    sunday: sunday ?? this.sunday,
    badge: badge ?? this.badge,
    rule: rule ?? this.rule,
    split: split ?? this.split,
    dots: dots ?? this.dots,
    outline: outline ?? this.outline,
    grip: grip ?? this.grip,
    wash: wash ?? this.wash,
    scrim: scrim ?? this.scrim,
  );

  List<Color> get _all => [
    page,
    card,
    sheet,
    cardOnSheet,
    side,
    float,
    menu,
    bar,
    field,
    chosen,
    fill,
    fillOnSheet,
    segments,
    segment,
    onSegment,
    tint,
    toast,
    onToast,
    cell,
    off,
    track,
    knob,
    thumb,
    ink,
    inkSoft,
    inkMuted,
    hint,
    inkOff,
    accent,
    onAccent,
    accentInk,
    danger,
    success,
    warning,
    sunday,
    badge,
    rule,
    split,
    dots,
    outline,
    grip,
    wash,
    scrim,
  ];

  /// Between [a] and [b] at [t].
  static OneColors lerp(OneColors a, OneColors b, double t) {
    if (identical(a, b) || a == b) return a;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return OneColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      page: l(a.page, b.page),
      card: l(a.card, b.card),
      sheet: l(a.sheet, b.sheet),
      cardOnSheet: l(a.cardOnSheet, b.cardOnSheet),
      side: l(a.side, b.side),
      float: l(a.float, b.float),
      menu: l(a.menu, b.menu),
      bar: l(a.bar, b.bar),
      field: l(a.field, b.field),
      chosen: l(a.chosen, b.chosen),
      fill: l(a.fill, b.fill),
      fillOnSheet: l(a.fillOnSheet, b.fillOnSheet),
      segments: l(a.segments, b.segments),
      segment: l(a.segment, b.segment),
      onSegment: l(a.onSegment, b.onSegment),
      tint: l(a.tint, b.tint),
      toast: l(a.toast, b.toast),
      onToast: l(a.onToast, b.onToast),
      cell: l(a.cell, b.cell),
      off: l(a.off, b.off),
      track: l(a.track, b.track),
      knob: l(a.knob, b.knob),
      thumb: l(a.thumb, b.thumb),
      ink: l(a.ink, b.ink),
      inkSoft: l(a.inkSoft, b.inkSoft),
      inkMuted: l(a.inkMuted, b.inkMuted),
      hint: l(a.hint, b.hint),
      inkOff: l(a.inkOff, b.inkOff),
      accent: l(a.accent, b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      accentInk: l(a.accentInk, b.accentInk),
      danger: l(a.danger, b.danger),
      success: l(a.success, b.success),
      warning: l(a.warning, b.warning),
      sunday: l(a.sunday, b.sunday),
      badge: l(a.badge, b.badge),
      rule: l(a.rule, b.rule),
      split: l(a.split, b.split),
      dots: l(a.dots, b.dots),
      outline: l(a.outline, b.outline),
      grip: l(a.grip, b.grip),
      wash: l(a.wash, b.wash),
      scrim: l(a.scrim, b.scrim),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OneColors &&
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
      ..add(ColorProperty('sheet', sheet))
      ..add(ColorProperty('cardOnSheet', cardOnSheet))
      ..add(ColorProperty('side', side))
      ..add(ColorProperty('float', float))
      ..add(ColorProperty('menu', menu))
      ..add(ColorProperty('bar', bar))
      ..add(ColorProperty('field', field))
      ..add(ColorProperty('chosen', chosen))
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('fillOnSheet', fillOnSheet))
      ..add(ColorProperty('segments', segments))
      ..add(ColorProperty('segment', segment))
      ..add(ColorProperty('onSegment', onSegment))
      ..add(ColorProperty('tint', tint))
      ..add(ColorProperty('toast', toast))
      ..add(ColorProperty('onToast', onToast))
      ..add(ColorProperty('cell', cell))
      ..add(ColorProperty('off', off))
      ..add(ColorProperty('track', track))
      ..add(ColorProperty('knob', knob))
      ..add(ColorProperty('thumb', thumb))
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('inkSoft', inkSoft))
      ..add(ColorProperty('inkMuted', inkMuted))
      ..add(ColorProperty('hint', hint))
      ..add(ColorProperty('inkOff', inkOff))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('onAccent', onAccent))
      ..add(ColorProperty('accentInk', accentInk))
      ..add(ColorProperty('danger', danger))
      ..add(ColorProperty('success', success))
      ..add(ColorProperty('warning', warning))
      ..add(ColorProperty('sunday', sunday))
      ..add(ColorProperty('badge', badge))
      ..add(ColorProperty('rule', rule))
      ..add(ColorProperty('split', split))
      ..add(ColorProperty('dots', dots))
      ..add(ColorProperty('outline', outline))
      ..add(ColorProperty('grip', grip))
      ..add(ColorProperty('wash', wash))
      ..add(ColorProperty('scrim', scrim));
  }
}

/// What a banner, a badge or a tag means. It decides the colour.
///
/// {@category Theme}
enum OneTone {
  /// No special meaning.
  neutral,

  /// What matters most on the page.
  accent,

  /// Something went well.
  success,

  /// Something to be careful about.
  warning,

  /// Something is wrong, or deletes something.
  danger;

  /// Its colour in [colors], which for [neutral] is that of text.
  Color of(OneColors colors) => switch (this) {
    neutral => colors.ink,
    accent => colors.accent,
    success => colors.success,
    warning => colors.warning,
    danger => colors.danger,
  };
}
