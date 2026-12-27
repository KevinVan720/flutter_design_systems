import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The twelve colours of Ant Design, each the sixth step of a palette of ten.
///
/// Any of them can be an app's main colour:
///
/// ```dart
/// AntThemeData.light(primary: AntHue.purple.color)
/// ```
///
/// {@category Theme}
enum AntHue {
  /// Dust red.
  red(Color(0xFFF5222D)),

  /// Volcano.
  volcano(Color(0xFFFA541C)),

  /// Sunset orange.
  orange(Color(0xFFFA8C16)),

  /// Calendula gold.
  gold(Color(0xFFFAAD14)),

  /// Sunrise yellow.
  yellow(Color(0xFFFADB14)),

  /// Lime.
  lime(Color(0xFFA0D911)),

  /// Polar green.
  green(Color(0xFF52C41A)),

  /// Cyan.
  cyan(Color(0xFF13C2C2)),

  /// Daybreak blue, the usual main colour.
  blue(Color(0xFF1677FF)),

  /// Geek blue.
  geekblue(Color(0xFF2F54EB)),

  /// Golden purple.
  purple(Color(0xFF722ED1)),

  /// Magenta.
  magenta(Color(0xFFEB2F96));

  const AntHue(this.color);

  /// The colour itself, on a light page.
  final Color color;
}

/// Ten steps of one colour, by Ant Design's own rule: from 1, a pale ground,
/// over 6, the colour itself, to 10, the darkest.
///
/// On a dark page the steps run the other way, from a deep ground to a pale
/// tone.
///
/// ```dart
/// final green = AntPalette.of(AntHue.green);
/// ColoredBox(color: green[1]);
/// ```
///
/// {@category Theme}
@immutable
class AntPalette {
  const AntPalette._(this._steps);

  /// The steps of [color], on a dark page when [dark], whose cards are
  /// [background].
  factory AntPalette.from(
    Color color, {
    bool dark = false,
    Color background = const Color(0xFF141414),
  }) {
    final own = _Hsv.of(color);
    final steps = [
      for (var i = 5; i > 0; i--) own.lighter(i),
      color.withValues(alpha: 1),
      for (var i = 1; i <= 4; i++) own.darker(i),
    ];
    if (!dark) return AntPalette._(List.unmodifiable(steps));
    return AntPalette._(
      List.unmodifiable([
        for (final (step, share) in _dark)
          antMix(background, steps[step], share),
      ]),
    );
  }

  /// The steps of [hue], on a dark page when [dark].
  factory AntPalette.of(AntHue hue, {bool dark = false}) =>
      _known[(hue, dark)] ??= AntPalette.from(hue.color, dark: dark);

  static final Map<(AntHue, bool), AntPalette> _known = {};

  // Which light step a dark one comes from, and how much of it shows.
  static const List<(int, double)> _dark = [
    (7, 0.15),
    (6, 0.25),
    (5, 0.30),
    (5, 0.45),
    (5, 0.65),
    (5, 0.85),
    (4, 0.90),
    (3, 0.95),
    (2, 0.97),
    (1, 0.98),
  ];

  /// These steps for someone who asks for more contrast: the two grounds stay,
  /// and the rest can be read on them. Not for an app.
  @internal
  AntPalette strong({required bool dark}) {
    final tone = antDeep(this[6], dark: dark);
    return AntPalette._([..._steps.take(2), for (var i = 2; i < 10; i++) tone]);
  }

  final List<Color> _steps;

  /// The step [step], 1 to 10.
  Color operator [](int step) {
    RangeError.checkValueInInterval(step, 1, 10, 'step');
    return _steps[step - 1];
  }

  /// The colour itself: step 6.
  Color get base => this[6];

  @override
  bool operator ==(Object other) =>
      other is AntPalette && listEquals(other._steps, _steps);

  @override
  int get hashCode => Object.hashAll(_steps);
}

int _byte(double channel) => (channel * 255).round();

/// [color] deep enough to be read easily on a light page, or pale enough for a
/// [dark] one. Not exported.
Color antDeep(Color color, {required bool dark}) {
  final end = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  for (var i = 0; ; i++) {
    final tone = antMix(color, end, i / 20);
    final light = tone.computeLuminance();
    if (i == 20 || (dark ? light > 0.52 : light < 0.08)) return tone;
  }
}

/// [from] with [share] of [to] in it, in whole steps of 255. Not exported.
Color antMix(Color from, Color to, double share) {
  int at(double a, double b) =>
      ((_byte(b) - _byte(a)) * share + _byte(a) + 1e-9).round();
  return Color.fromARGB(
    255,
    at(from.r, to.r),
    at(from.g, to.g),
    at(from.b, to.b),
  );
}

/// The clearest colour that looks like [color] on [ground]. Not exported.
Color antClear(Color color, Color ground) {
  final front = [_byte(color.r), _byte(color.g), _byte(color.b)];
  final back = [_byte(ground.r), _byte(ground.g), _byte(ground.b)];
  for (var share = 1; share <= 100; share++) {
    final a = share / 100;
    final c = [
      for (var i = 0; i < 3; i++) ((front[i] - back[i] * (1 - a)) / a).round(),
    ];
    if (c.every((v) => v >= 0 && v <= 255)) {
      return Color.fromRGBO(c[0], c[1], c[2], a);
    }
  }
  return color;
}

// Hue in whole degrees, saturation and value from 0 to 1.
class _Hsv {
  const _Hsv(this.h, this.s, this.v);

  factory _Hsv.of(Color color) {
    final r = _byte(color.r), g = _byte(color.g), b = _byte(color.b);
    final most = math.max(r, math.max(g, b));
    final least = math.min(r, math.min(g, b));
    final range = most - least;
    if (range == 0) return _Hsv(0, 0, most / 255);
    final sector = most == r
        ? (g - b) / range + (g < b ? 6 : 0)
        : most == g
        ? (b - r) / range + 2
        : (r - g) / range + 4;
    return _Hsv((60 * sector).round(), range / most, most / 255);
  }

  final int h;
  final double s, v;

  bool get _isGrey => h == 0 && s == 0;

  // Warm colours turn one way as they get lighter, cold ones the other.
  int _hue(int turn) => (h >= 60 && h <= 240 ? h - turn : h + turn) % 360;

  static double _round(double value) => (value * 100).round() / 100;

  Color lighter(int i) {
    var sat = s;
    if (!_isGrey) {
      sat = s - 0.16 * i;
      if (i == 5 && sat > 0.1) sat = 0.1;
      sat = _round(math.max(0.06, math.min(1, sat)));
    }
    return _rgb(_hue(2 * i), sat, _round(math.min(1, v + 0.05 * i)));
  }

  Color darker(int i) {
    var sat = s;
    if (!_isGrey) {
      sat = i == 4 ? s + 0.16 : s + 0.05 * i;
      sat = _round(math.max(0.06, math.min(1, sat)));
    }
    return _rgb(_hue(-2 * i), sat, _round(math.max(0, v - 0.15 * i)));
  }

  static Color _rgb(int h, double s, double v) {
    final at = h / 60;
    final sector = at.floor();
    final part = at - sector;
    int c(double share) => (v * share * 255).round();
    final full = c(1), p = c(1 - s), q = c(1 - s * part);
    final t = c(1 - s * (1 - part));
    final (r, g, b) = switch (sector) {
      0 => (full, t, p),
      1 => (q, full, p),
      2 => (p, full, t),
      3 => (p, q, full),
      4 => (t, p, full),
      _ => (full, p, q),
    };
    return Color.fromARGB(255, r, g, b);
  }
}
