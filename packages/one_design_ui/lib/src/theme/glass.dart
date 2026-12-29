import 'dart:ui' show Color, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;

/// How much shows through what floats: dialogs and the buttons over a page let
/// a good part of what is behind them through, menus and the bar at the foot
/// only a breath.
///
/// Every value but [tint] is a multiple of the look's own, so that one number
/// changes all of these pieces alike. It goes in the same three places as the
/// other values of `OneFeel`, and a value left null is the next place's.
///
/// ```dart
/// OneApp(
///   feel: const OneFeel(glass: OneGlass.solid),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class OneGlass with Diagnosticable {
  /// Pieces with the values given; the rest are the next place's.
  const OneGlass({
    this.tint,
    this.through,
    this.blur,
    this.vividness,
    this.edge,
  }) : assert(through == null || through >= 0),
       assert(blur == null || blur >= 0),
       assert(vividness == null || vividness >= 0),
       assert(edge == null || edge >= 0);

  /// One UI as it was designed.
  static const OneGlass standard = OneGlass(
    through: 1,
    blur: 1,
    vividness: 1,
    edge: 1,
  );

  /// Pieces nothing shows through, with a shadow and a thin edge. Someone who
  /// asks their system for more contrast always gets them.
  static const OneGlass solid = OneGlass(
    through: 0,
    blur: 0,
    vividness: 1,
    edge: 1,
  );

  /// The colour of these pieces; each one's own when null.
  final Color? tint;

  /// How much of what lies behind comes through; 0 for none.
  final double? through;

  /// How far what lies behind is blurred.
  final double? blur;

  /// How strong the colours behind come through; at 0 as they are.
  final double? vividness;

  /// How bright the thin line on their edge is; 0 for none.
  final double? edge;

  /// This with [other]'s values over it where [other] gives them.
  OneGlass merge(OneGlass? other) => other == null
      ? this
      : OneGlass(
          tint: other.tint ?? tint,
          through: other.through ?? through,
          blur: other.blur ?? blur,
          vividness: other.vividness ?? vividness,
          edge: other.edge ?? edge,
        );

  /// This with the values given changed.
  OneGlass copyWith({
    Color? tint,
    double? through,
    double? blur,
    double? vividness,
    double? edge,
  }) => OneGlass(
    tint: tint ?? this.tint,
    through: through ?? this.through,
    blur: blur ?? this.blur,
    vividness: vividness ?? this.vividness,
    edge: edge ?? this.edge,
  );

  /// Between [a] and [b].
  static OneGlass? lerp(OneGlass? a, OneGlass? b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1 || a == null || b == null) return t < 0.5 ? a : b;
    double? l(double? x, double? y) =>
        x == null || y == null ? (t < 0.5 ? x : y) : lerpDouble(x, y, t);
    final from = a.tint, to = b.tint;
    return OneGlass(
      tint: from == null || to == null
          ? (t < 0.5 ? from : to)
          : Color.lerp(from, to, t),
      through: l(a.through, b.through),
      blur: l(a.blur, b.blur),
      vividness: l(a.vividness, b.vividness),
      edge: l(a.edge, b.edge),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OneGlass &&
      other.tint == tint &&
      other.through == through &&
      other.blur == blur &&
      other.vividness == vividness &&
      other.edge == edge;

  @override
  int get hashCode => Object.hash(tint, through, blur, vividness, edge);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('tint', tint, defaultValue: null))
      ..add(DoubleProperty('through', through, defaultValue: null))
      ..add(DoubleProperty('blur', blur, defaultValue: null))
      ..add(DoubleProperty('vividness', vividness, defaultValue: null))
      ..add(DoubleProperty('edge', edge, defaultValue: null));
  }
}
