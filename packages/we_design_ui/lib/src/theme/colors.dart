import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// WeUI's colours: white on grey, one green for what matters, blue-grey for
/// words that can be pressed. Each says which of WeUI's tokens it is.
///
/// [careLight] and [careDark] are WeUI's care mode, for readers who need words
/// and signs to stand out more: a theme takes them when the system asks for
/// more contrast, or from the start with `care: true`.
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
  /// Every colour given.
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

  /// The colours of the light look.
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

  /// The colours of the dark look.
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

  /// The light look in care mode: darker words, a deeper green.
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

  /// The dark look in care mode: lighter words.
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

  /// Light or dark.
  final Brightness brightness;

  /// The page. WeUI calls it BG-0.
  final Color page;

  /// A tab bar, and the ground of an action sheet. BG-1.
  final Color bar;

  /// Rows, cards, dialogs, sheets. BG-2.
  final Color card;

  /// The block behind the chosen row of a picker. BG-3.
  final Color block;

  /// The dark square in the middle of the page, and a tooltip. BG-4.
  final Color toast;

  /// What stands higher than a sheet: a menu. BG-5.
  final Color raised;

  /// Words and icons. FG-0.
  final Color ink;

  /// The second of two actions. FG-HALF.
  final Color inkHalf;

  /// Labels, second lines, names of groups. FG-1.
  final Color inkMuted;

  /// Hints, notes, arrows. FG-2.
  final Color inkFaint;

  /// The words of a part that is off. FG-4.
  final Color inkOff;

  /// A line between two things, and what lies over a row while it is held.
  /// FG-3.
  final Color line;

  /// The ground of a plain button and of what is off. FG-5.
  final Color fill;

  /// The one main action, the open place, what is on. BRAND.
  final Color accent;

  /// Words and icons on [accent].
  final Color onAccent;

  /// Words that can be pressed. LINK.
  final Color link;

  /// What is wrong, what destroys something, a badge. RED.
  final Color danger;

  /// What needs a look before it goes wrong. ORANGE.
  final Color warning;

  /// YELLOW.
  final Color yellow;

  /// GREEN.
  final Color green;

  /// The reader's own words in a talk. LIGHTGREEN, in care mode too: the dark
  /// green WeUI has there is for signs on white, and black words on it are hard
  /// to read.
  final Color lightGreen;

  /// What is only told. BLUE.
  final Color blue;

  /// The second line of a chart. INDIGO.
  final Color indigo;

  /// PURPLE.
  final Color purple;

  /// What lies over a part under a pointer.
  final Color hover;

  /// What lies over a filled button while it is held.
  final Color mask;

  /// What dims the page under a dialog.
  final Color scrim;

  /// Whether these are the colours of the dark look.
  bool get isDark => brightness == Brightness.dark;

  /// [color] with the quiet tone of a pointer over it.
  Color hovered(Color color) => Color.alphaBlend(hover, color);

  /// [color] with the grey of a finger that holds it.
  Color held(Color color) => Color.alphaBlend(line, color);

  /// These with [color] in place of the green, and white words on it, or black
  /// ones where it is light.
  WeColors withAccent(Color color) => copyWith(
    accent: color,
    onAccent: color.computeLuminance() > 0.6
        ? const Color(0xE6000000)
        : const Color(0xFFFFFFFF),
  );

  /// These colours in care mode. One that an app has changed stays as it is.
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

  /// A copy with the colours given changed.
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

/// What a banner, a badge or a tag says about its words.
///
/// {@category Theme}
enum WeTone {
  /// Only a name: the greys and the ink.
  neutral,

  /// Something to know.
  info,

  /// It went well.
  success,

  /// It needs a look.
  warning,

  /// It is wrong, or destroys something.
  danger;

  /// Its colour among [colors]; the ink for [neutral].
  Color of(WeColors colors) => switch (this) {
    neutral => colors.ink,
    info => colors.blue,
    success => colors.accent,
    warning => colors.warning,
    danger => colors.danger,
  };
}
