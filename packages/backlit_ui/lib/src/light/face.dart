import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'lamps.dart';

/// The lamp behind a panel, or in an opening: how bright it is and how far
/// the panel hangs in front of the wall.
///
/// {@category Light}
@immutable
class BacklitLamp with Diagnosticable {
  /// A lamp of [power] behind a panel that hangs [gap] from the wall.
  const BacklitLamp({this.power = 0.6, this.gap = 9})
    : assert(power >= 0),
      assert(gap > 0);

  /// How bright it is, 1 for the brightest thing on a page.
  final double power;

  /// How far the panel hangs from the wall, in logical pixels: about as far as
  /// the bright part of its light goes.
  final double gap;

  /// This with the values given changed.
  BacklitLamp copyWith({double? power, double? gap}) =>
      BacklitLamp(power: power ?? this.power, gap: gap ?? this.gap);

  @override
  bool operator ==(Object other) =>
      other is BacklitLamp && other.power == power && other.gap == gap;

  @override
  int get hashCode => Object.hash(power, gap);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('power', power))
      ..add(DoubleProperty('gap', gap));
  }
}

/// How one piece looks at one moment: a panel in front of the wall, or an
/// opening in it, and its light.
///
/// {@category Light}
@immutable
class BacklitFace with Diagnosticable {
  /// A panel filled with [fill]. With a [lamp] its light falls on the wall
  /// round it; without one it is dark.
  const BacklitFace({
    required this.fill,
    this.radius = 21,
    this.opacity = 1,
    this.lamp,
    this.gap = 9,
    this.touch = 1,
    this.line = 0,
    this.lamps,
    this.edge,
  }) : isOpening = false,
       level = 0,
       value = null,
       isUpward = false,
       follows = false,
       hasBothLamps = true,
       rim = null;

  /// An opening in the wall, [fill] deep inside. With a [lamp] there is light
  /// round its rim, and it is full of light up to [level].
  const BacklitFace.opening({
    required this.fill,
    this.radius = 15,
    this.opacity = 1,
    this.lamp,
    this.gap = 11,
    this.touch = 1,
    this.line = 0,
    this.lamps,
    this.edge,
    this.rim,
    this.level = 0,
    this.value,
    this.isUpward = false,
    this.follows = false,
    this.hasBothLamps = false,
  }) : isOpening = true;

  /// Whether it is an opening, with its light inside.
  final bool isOpening;

  /// The colour of the panel, or of the dark inside the opening. Its opacity
  /// is drawn too.
  final Color fill;

  /// The corner radius; half the shorter side at most.
  final double radius;

  /// The whole piece's opacity, its light's too.
  final double opacity;

  /// Its light at rest, or null when it is dark.
  final BacklitLamp? lamp;

  /// How far it hangs from the wall while it has no [lamp] of its own, for the
  /// light a pointer or keyboard focus brings.
  final double gap;

  /// How much light a pointer and a press bring: 1 as a button's, 0 none.
  final double touch;

  /// Keyboard focus, 0 to 1: a line on its edge, and light.
  final double line;

  /// Its lamps' colours, in place of the theme's.
  final BacklitLamps? lamps;

  /// The colour of a line round it, where a colour says something without
  /// light: what is wrong, the main action.
  final Color? edge;

  /// The colour of a line round an opening with nothing in it, which goes as
  /// light fills it: a small opening, such as an empty checkbox, would be hard
  /// to find without.
  final Color? rim;

  /// How far an opening is filled with light, 0 to 1, from the start of the
  /// line.
  final double level;

  /// The colour it is full of without light; [BacklitColors.value] when null.
  final Color? value;

  /// Whether [level] rises from the bottom, as a chart's bar does.
  final bool isUpward;

  /// Whether [level] keeps up with a finger rather than gliding to where it
  /// is.
  final bool follows;

  /// Whether an opening's light has both lamps' colours; the upper one's alone
  /// when false.
  final bool hasBothLamps;

  /// How far it hangs from the wall: its lamp's, or [gap].
  double get distance => lamp?.gap ?? gap;

  /// This with the values given changed.
  BacklitFace copyWith({
    Color? fill,
    double? radius,
    double? opacity,
    BacklitLamp? lamp,
    double? gap,
    double? touch,
    double? line,
    BacklitLamps? lamps,
    Color? edge,
    Color? rim,
    double? level,
    Color? value,
  }) => isOpening
      ? BacklitFace.opening(
          fill: fill ?? this.fill,
          radius: radius ?? this.radius,
          opacity: opacity ?? this.opacity,
          lamp: lamp ?? this.lamp,
          gap: gap ?? this.gap,
          touch: touch ?? this.touch,
          line: line ?? this.line,
          lamps: lamps ?? this.lamps,
          edge: edge ?? this.edge,
          rim: rim ?? this.rim,
          level: level ?? this.level,
          value: value ?? this.value,
          isUpward: isUpward,
          follows: follows,
          hasBothLamps: hasBothLamps,
        )
      : BacklitFace(
          fill: fill ?? this.fill,
          radius: radius ?? this.radius,
          opacity: opacity ?? this.opacity,
          lamp: lamp ?? this.lamp,
          gap: gap ?? this.gap,
          touch: touch ?? this.touch,
          line: line ?? this.line,
          lamps: lamps ?? this.lamps,
          edge: edge ?? this.edge,
        );

  /// This with its lamp out, and nothing a pointer could light.
  BacklitFace unlit() => isOpening
      ? BacklitFace.opening(
          fill: fill,
          radius: radius,
          opacity: opacity,
          gap: distance,
          touch: 0,
          edge: edge,
          rim: rim,
          level: level,
          value: value,
          isUpward: isUpward,
          follows: follows,
          hasBothLamps: hasBothLamps,
        )
      : BacklitFace(
          fill: fill,
          radius: radius,
          opacity: opacity,
          gap: distance,
          touch: 0,
          edge: edge,
        );

  /// Between [a] and [b]; what can't be between changes at the middle.
  static BacklitFace lerp(BacklitFace a, BacklitFace b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    final near = t < 0.5 ? a : b;
    final lit = a.lamp != null || b.lamp != null;
    return near.copyWith(
      fill: Color.lerp(a.fill, b.fill, t),
      radius: lerpDouble(a.radius, b.radius, t),
      opacity: lerpDouble(a.opacity, b.opacity, t),
      lamp: lit
          ? BacklitLamp(
              power: lerpDouble(a.lamp?.power ?? 0, b.lamp?.power ?? 0, t)!,
              gap: lerpDouble(a.distance, b.distance, t)!,
            )
          : null,
      gap: lerpDouble(a.gap, b.gap, t),
      touch: lerpDouble(a.touch, b.touch, t),
      line: lerpDouble(a.line, b.line, t),
      level: lerpDouble(a.level, b.level, t),
      value: Color.lerp(a.value ?? b.value, b.value ?? a.value, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BacklitFace &&
      other.isOpening == isOpening &&
      other.fill == fill &&
      other.radius == radius &&
      other.opacity == opacity &&
      other.lamp == lamp &&
      other.gap == gap &&
      other.touch == touch &&
      other.line == line &&
      other.lamps == lamps &&
      other.edge == edge &&
      other.rim == rim &&
      other.level == level &&
      other.value == value &&
      other.isUpward == isUpward &&
      other.follows == follows &&
      other.hasBothLamps == hasBothLamps;

  @override
  int get hashCode => Object.hash(
    isOpening,
    fill,
    radius,
    opacity,
    lamp,
    gap,
    touch,
    line,
    lamps,
    edge,
    rim,
    level,
    value,
    isUpward,
    follows,
    hasBothLamps,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'isOpening',
          value: isOpening,
          ifTrue: 'opening',
          ifFalse: 'panel',
        ),
      )
      ..add(ColorProperty('fill', fill))
      ..add(DoubleProperty('radius', radius))
      ..add(DiagnosticsProperty<BacklitLamp>('lamp', lamp, defaultValue: null))
      ..add(DoubleProperty('level', level, defaultValue: 0.0))
      ..add(ColorProperty('value', value, defaultValue: null));
  }
}
