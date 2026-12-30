import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The colours of a theme.
///
/// [careLight] and [careDark] have stronger colours for text. A user who asked
/// the device for more contrast gets them, or everybody with `care: true` in
/// [WeThemeData].
///
/// ```dart
/// WeThemeData.light().copyWith(
///   colors: WeColors.light.copyWith(page: const Color(0xFFF7F7F7)),
/// )
/// ```
///
/// {@category Theme}
@immutable
class WeColors with Diagnosticable {
  /// Colours with every value given.
  const WeColors({
    required this.brightness,
    required this.page,
    required this.bar,
    required this.card,
    required this.block,
    required this.toast,
    required this.raised,
    required this.ink,
    required this.inkHalf,
    required this.inkMuted,
    required this.inkFaint,
    required this.inkOff,
    required this.line,
    required this.fill,
    required this.accent,
    required this.onAccent,
    required this.link,
    required this.danger,
    required this.warning,
    required this.yellow,
    required this.green,
    required this.lightGreen,
    required this.blue,
    required this.indigo,
    required this.purple,
    required this.hover,
    required this.mask,
    required this.scrim,
  });

  /// The colours of the light theme.
  static const WeColors light = WeColors(
    brightness: Brightness.light,
    page: Color(0xFFEDEDED),
    bar: Color(0xFFF7F7F7),
    card: Color(0xFFFFFFFF),
    block: Color(0xFFF7F7F7),
    toast: Color(0xFF4C4C4C),
    raised: Color(0xFFFFFFFF),
    ink: Color(0xE6000000),
    inkHalf: Color(0xE6000000),
    inkMuted: Color(0x8C000000),
    inkFaint: Color(0x4D000000),
    inkOff: Color(0x26000000),
    line: Color(0x1A000000),
    fill: Color(0x0D000000),
    accent: Color(0xFF07C160),
    onAccent: Color(0xFFFFFFFF),
    link: Color(0xFF576B95),
    danger: Color(0xFFFA5151),
    warning: Color(0xFFFA9D3B),
    yellow: Color(0xFFFFC300),
    green: Color(0xFF91D300),
    lightGreen: Color(0xFF95EC69),
    blue: Color(0xFF10AEFF),
    indigo: Color(0xFF1485EE),
    purple: Color(0xFF6467F0),
    hover: Color(0x05000000),
    mask: Color(0x33000000),
    scrim: Color(0x80000000),
  );

  /// The colours of the dark theme.
  static const WeColors dark = WeColors(
    brightness: Brightness.dark,
    page: Color(0xFF111111),
    bar: Color(0xFF1E1E1E),
    card: Color(0xFF191919),
    block: Color(0xFF202020),
    toast: Color(0xFF404040),
    raised: Color(0xFF2C2C2C),
    ink: Color(0xCCFFFFFF),
    inkHalf: Color(0x99FFFFFF),
    inkMuted: Color(0x80FFFFFF),
    inkFaint: Color(0x4DFFFFFF),
    inkOff: Color(0x26FFFFFF),
    line: Color(0x1AFFFFFF),
    fill: Color(0x1AFFFFFF),
    accent: Color(0xFF07C160),
    onAccent: Color(0xFFFFFFFF),
    link: Color(0xFF7D90A9),
    danger: Color(0xFFFA5151),
    warning: Color(0xFFC87D2F),
    yellow: Color(0xFFCC9C00),
    green: Color(0xFF74A800),
    lightGreen: Color(0xFF3EB575),
    blue: Color(0xFF10AEFF),
    indigo: Color(0xFF1196FF),
    purple: Color(0xFF8183FF),
    hover: Color(0x08FFFFFF),
    mask: Color(0x33FFFFFF),
    scrim: Color(0x80000000),
  );

  /// The light colours with darker text and a darker green.
  static const WeColors careLight = WeColors(
    brightness: Brightness.light,
    page: Color(0xFFEDEDED),
    bar: Color(0xFFF7F7F7),
    card: Color(0xFFFFFFFF),
    block: Color(0xFFF7F7F7),
    toast: Color(0xFF4C4C4C),
    raised: Color(0xFFFFFFFF),
    ink: Color(0xFF000000),
    inkHalf: Color(0xFF000000),
    inkMuted: Color(0x99000000),
    inkFaint: Color(0x6B000000),
    inkOff: Color(0x26000000),
    line: Color(0x1A000000),
    fill: Color(0x0D000000),
    accent: Color(0xFF018942),
    onAccent: Color(0xFFFFFFFF),
    link: Color(0xFF576B95),
    danger: Color(0xFFDC3636),
    warning: Color(0xFFE17719),
    yellow: Color(0xFFBB8E00),
    green: Color(0xFF4F8400),
    lightGreen: Color(0xFF95EC69),
    blue: Color(0xFF007DBB),
    indigo: Color(0xFF0075E2),
    purple: Color(0xFF6265F1),
    hover: Color(0x05000000),
    mask: Color(0x33000000),
    scrim: Color(0x80000000),
  );

  /// The dark colours with lighter text.
  static const WeColors careDark = WeColors(
    brightness: Brightness.dark,
    page: Color(0xFF111111),
    bar: Color(0xFF1E1E1E),
    card: Color(0xFF191919),
    block: Color(0xFF202020),
    toast: Color(0xFF404040),
    raised: Color(0xFF2C2C2C),
    ink: Color(0xD9FFFFFF),
    inkHalf: Color(0xA6FFFFFF),
    inkMuted: Color(0x8CFFFFFF),
    inkFaint: Color(0x59FFFFFF),
    inkOff: Color(0x26FFFFFF),
    line: Color(0x1AFFFFFF),
    fill: Color(0x1AFFFFFF),
    accent: Color(0xFF07C160),
    onAccent: Color(0xFFFFFFFF),
    link: Color(0xFF7D90A9),
    danger: Color(0xFFFA5151),
    warning: Color(0xFFC87D2F),
    yellow: Color(0xFFCC9C00),
    green: Color(0xFF74A800),
    lightGreen: Color(0xFF3EB575),
    blue: Color(0xFF10AEFF),
    indigo: Color(0xFF1196FF),
    purple: Color(0xFF8183FF),
    hover: Color(0x08FFFFFF),
    mask: Color(0x33FFFFFF),
    scrim: Color(0x80000000),
  );

  /// Whether it is light or dark.
  final Brightness brightness;

  /// The background of the page; BG-0 in WeUI.
  final Color page;

  /// The background of a tab bar and an action sheet; BG-1.
  final Color bar;

  /// The background of rows, cards, dialogs and sheets; BG-2.
  final Color card;

  /// The background of the selected row of a picker; BG-3.
  final Color block;

  /// The background of a toast and a tooltip; BG-4.
  final Color toast;

  /// The background of a menu; BG-5.
  final Color raised;

  /// Text and icons; FG-0.
  final Color ink;

  /// The text of the less important of two buttons; FG-HALF.
  final Color inkHalf;

  /// Labels, second lines and the titles of groups; FG-1.
  final Color inkMuted;

  /// Hints, notes and arrows; FG-2.
  final Color inkFaint;

  /// The text of something disabled; FG-4.
  final Color inkOff;

  /// Lines, and the colour over a pressed row; FG-3.
  final Color line;

  /// The background of a grey button and of something disabled; FG-5.
  final Color fill;

  /// The main button, the current page and what is on; BRAND.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// Text that can be pressed; LINK.
  final Color link;

  /// Errors, buttons that delete something, and badges; RED.
  final Color danger;

  /// Warnings; ORANGE.
  final Color warning;

  /// Yellow; YELLOW.
  final Color yellow;

  /// A light green; GREEN.
  final Color green;

  /// The background of the user's own messages in a chat; LIGHTGREEN.
  final Color lightGreen;

  /// Information; BLUE.
  final Color blue;

  /// The second line of a chart; INDIGO.
  final Color indigo;

  /// Purple; PURPLE.
  final Color purple;

  /// The colour over something under the pointer.
  final Color hover;

  /// The colour over a filled button while it is pressed.
  final Color mask;

  /// The colour over the page behind a dialog.
  final Color scrim;

  /// Whether these are dark colours.
  bool get isDark => brightness == Brightness.dark;

  /// [color] for something under the pointer.
  Color hovered(Color color) => Color.alphaBlend(hover, color);

  /// [color] for something that is pressed.
  Color held(Color color) => Color.alphaBlend(line, color);

  /// A copy with [color] instead of the green, and white or black text on it.
  WeColors withAccent(Color color) => copyWith(
    accent: color,
    onAccent: color.computeLuminance() > 0.6
        ? const Color(0xE6000000)
        : const Color(0xFFFFFFFF),
  );

  /// A copy with stronger colours for text. Those that you changed stay as they
  /// are.
  WeColors get care {
    final from = isDark ? dark : light, to = isDark ? careDark : careLight;
    if (this == to) return this;
    final was = from._all, own = _all, next = to._all;
    return _of(brightness, [
      for (var i = 0; i < own.length; i++) own[i] == was[i] ? next[i] : own[i],
    ]);
  }

  static WeColors _of(Brightness brightness, List<Color> all) => WeColors(
    brightness: brightness,
    page: all[0],
    bar: all[1],
    card: all[2],
    block: all[3],
    toast: all[4],
    raised: all[5],
    ink: all[6],
    inkHalf: all[7],
    inkMuted: all[8],
    inkFaint: all[9],
    inkOff: all[10],
    line: all[11],
    fill: all[12],
    accent: all[13],
    onAccent: all[14],
    link: all[15],
    danger: all[16],
    warning: all[17],
    yellow: all[18],
    green: all[19],
    lightGreen: all[20],
    blue: all[21],
    indigo: all[22],
    purple: all[23],
    hover: all[24],
    mask: all[25],
    scrim: all[26],
  );

  /// A copy with the values you give.
  WeColors copyWith({
    Brightness? brightness,
    Color? page,
    Color? bar,
    Color? card,
    Color? block,
    Color? toast,
    Color? raised,
    Color? ink,
    Color? inkHalf,
    Color? inkMuted,
    Color? inkFaint,
    Color? inkOff,
    Color? line,
    Color? fill,
    Color? accent,
    Color? onAccent,
    Color? link,
    Color? danger,
    Color? warning,
    Color? yellow,
    Color? green,
    Color? lightGreen,
    Color? blue,
    Color? indigo,
    Color? purple,
    Color? hover,
    Color? mask,
    Color? scrim,
  }) => WeColors(
    brightness: brightness ?? this.brightness,
    page: page ?? this.page,
    bar: bar ?? this.bar,
    card: card ?? this.card,
    block: block ?? this.block,
    toast: toast ?? this.toast,
    raised: raised ?? this.raised,
    ink: ink ?? this.ink,
    inkHalf: inkHalf ?? this.inkHalf,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    inkOff: inkOff ?? this.inkOff,
    line: line ?? this.line,
    fill: fill ?? this.fill,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    link: link ?? this.link,
    danger: danger ?? this.danger,
    warning: warning ?? this.warning,
    yellow: yellow ?? this.yellow,
    green: green ?? this.green,
    lightGreen: lightGreen ?? this.lightGreen,
    blue: blue ?? this.blue,
    indigo: indigo ?? this.indigo,
    purple: purple ?? this.purple,
    hover: hover ?? this.hover,
    mask: mask ?? this.mask,
    scrim: scrim ?? this.scrim,
  );

  List<Color> get _all => [
    page,
    bar,
    card,
    block,
    toast,
    raised,
    ink,
    inkHalf,
    inkMuted,
    inkFaint,
    inkOff,
    line,
    fill,
    accent,
    onAccent,
    link,
    danger,
    warning,
    yellow,
    green,
    lightGreen,
    blue,
    indigo,
    purple,
    hover,
    mask,
    scrim,
  ];

  /// Between [a] and [b].
  static WeColors lerp(WeColors a, WeColors b, double t) {
    if (identical(a, b) || a == b) return a;
    final from = a._all, to = b._all;
    return _of(t < 0.5 ? a.brightness : b.brightness, [
      for (var i = 0; i < from.length; i++) Color.lerp(from[i], to[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeColors &&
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

/// The kind of a banner, a badge or a tag, which sets its colour.
///
/// {@category Theme}
enum WeTone {
  /// Nothing special; grey.
  neutral,

  /// Information; blue.
  info,

  /// A success; green.
  success,

  /// A warning; orange.
  warning,

  /// An error, or something that is deleted; red.
  danger;

  /// Its colour in [colors]; that of the text for [neutral].
  Color of(WeColors colors) => switch (this) {
    neutral => colors.ink,
    info => colors.blue,
    success => colors.accent,
    warning => colors.warning,
    danger => colors.danger,
  };
}
