import 'dart:ui' show Color, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;

/// The glass of what floats: bars, menus, dialogs, round buttons over a page,
/// and the cards of a page with a ground of its own.
///
/// Every value but [color] is a multiple of the look's own, so that one number
/// changes every glass piece alike. It goes in the same three places as the
/// other values of `HyperFeel`, and a value left null is the next place's.
///
/// ```dart
/// HyperApp(
///   feel: const HyperFeel(glass: HyperGlass.quiet),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class HyperGlass with Diagnosticable {
  /// Glass with the values given; the rest are the next place's.
  const HyperGlass({
    this.color,
    this.tint,
    this.blur,
    this.vividness,
    this.rim,
    this.light,
    this.bend,
    this.bendDepth,
  }) : assert(tint == null || tint >= 0),
       assert(blur == null || blur >= 0),
       assert(vividness == null || vividness >= 0),
       assert(rim == null || rim >= 0),
       assert(light == null || light >= 0),
       assert(bend == null || bend >= 0),
       assert(bendDepth == null || bendDepth >= 0);

  /// Hyper as it was designed.
  static const HyperGlass full = HyperGlass(
    tint: 1,
    blur: 1,
    vividness: 1,
    rim: 1,
    light: 1,
    bend: 1,
    bendDepth: 1,
  );

  /// Milkier, with half a rim, little light and a flat edge.
  static const HyperGlass quiet = HyperGlass(
    tint: 1.25,
    blur: 1,
    vividness: 1,
    rim: 0.5,
    light: 0.4,
    bend: 0,
    bendDepth: 1,
  );

  /// None: solid pieces with a shadow. Someone who asks their system for more
  /// contrast always gets it.
  static const HyperGlass off = HyperGlass(
    tint: 100,
    blur: 0,
    vividness: 1,
    rim: 0,
    light: 0,
    bend: 0,
    bendDepth: 1,
  );

  /// The colour the glass is tinted with; each piece's own when null.
  final Color? color;

  /// How much of that colour covers what lies behind: 0 is clear, and from
  /// about 2 on nothing shows through.
  final double? tint;

  /// How far what lies behind is blurred.
  final double? blur;

  /// How strong the colours behind it come through; at 0 they are grey.
  final double? vividness;

  /// How bright the thin rim is.
  final double? rim;

  /// How bright the light is that wells up under a finger.
  final double? light;

  /// How far the edge of a clear piece bends the picture behind it, as a card
  /// does on a page with a picture; 0 for a flat edge.
  final double? bend;

  /// How wide that edge is.
  final double? bendDepth;

  /// This with [other]'s values over it where [other] gives them.
  HyperGlass merge(HyperGlass? other) => other == null
      ? this
      : HyperGlass(
          color: other.color ?? color,
          tint: other.tint ?? tint,
          blur: other.blur ?? blur,
          vividness: other.vividness ?? vividness,
          rim: other.rim ?? rim,
          light: other.light ?? light,
          bend: other.bend ?? bend,
          bendDepth: other.bendDepth ?? bendDepth,
        );

  /// This with the values given changed.
  HyperGlass copyWith({
    Color? color,
    double? tint,
    double? blur,
    double? vividness,
    double? rim,
    double? light,
    double? bend,
    double? bendDepth,
  }) => HyperGlass(
    color: color ?? this.color,
    tint: tint ?? this.tint,
    blur: blur ?? this.blur,
    vividness: vividness ?? this.vividness,
    rim: rim ?? this.rim,
    light: light ?? this.light,
    bend: bend ?? this.bend,
    bendDepth: bendDepth ?? this.bendDepth,
  );

  /// Between [a] and [b].
  static HyperGlass? lerp(HyperGlass? a, HyperGlass? b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1 || a == null || b == null) return t < 0.5 ? a : b;
    double? l(double? x, double? y) =>
        x == null || y == null ? (t < 0.5 ? x : y) : lerpDouble(x, y, t);
    final from = a.color, to = b.color;
    return HyperGlass(
      color: from == null || to == null
          ? (t < 0.5 ? from : to)
          : Color.lerp(from, to, t),
      tint: l(a.tint, b.tint),
      blur: l(a.blur, b.blur),
      vividness: l(a.vividness, b.vividness),
      rim: l(a.rim, b.rim),
      light: l(a.light, b.light),
      bend: l(a.bend, b.bend),
      bendDepth: l(a.bendDepth, b.bendDepth),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HyperGlass &&
      other.color == color &&
      other.tint == tint &&
      other.blur == blur &&
      other.vividness == vividness &&
      other.rim == rim &&
      other.light == light &&
      other.bend == bend &&
      other.bendDepth == bendDepth;

  @override
  int get hashCode =>
      Object.hash(color, tint, blur, vividness, rim, light, bend, bendDepth);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('tint', tint, defaultValue: null))
      ..add(DoubleProperty('blur', blur, defaultValue: null))
      ..add(DoubleProperty('vividness', vividness, defaultValue: null))
      ..add(DoubleProperty('rim', rim, defaultValue: null))
      ..add(DoubleProperty('light', light, defaultValue: null))
      ..add(DoubleProperty('bend', bend, defaultValue: null))
      ..add(DoubleProperty('bendDepth', bendDepth, defaultValue: null));
  }
}
