import 'dart:ui' show Color, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;

/// How much of what is behind them shows through dialogs, menus, bars and round
/// buttons above a page. All values except [tint] are multiples of One UI's
/// own.
///
/// Set it in `OneFeel.glass`. A value that is null comes from the theme.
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
  /// Only the given values; the others stay null.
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

  /// The values of One UI.
  static const OneGlass standard = OneGlass(
    through: 1,
    blur: 1,
    vividness: 1,
    edge: 1,
  );

  /// Nothing shows through, and there is a shadow and a thin outline. The
  /// system setting for more contrast always gives this.
  static const OneGlass solid = OneGlass(
    through: 0,
    blur: 0,
    vividness: 1,
    edge: 1,
  );

  /// The colour of these surfaces; null takes that of each component.
  final Color? tint;

  /// How much of what is behind them shows through; 0 for nothing.
  final double? through;

  /// How strongly what is behind it is blurred.
  final double? blur;

  /// How strong the colours behind it are; with 0 they stay as they are.
  final double? vividness;

  /// How bright their thin outline is; 0 for none.
  final double? edge;

  /// A copy with the values that [other] has.
  OneGlass merge(OneGlass? other) => other == null
      ? this
      : OneGlass(
          tint: other.tint ?? tint,
          through: other.through ?? through,
          blur: other.blur ?? blur,
          vividness: other.vividness ?? vividness,
          edge: other.edge ?? edge,
        );

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t].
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
