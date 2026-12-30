import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'metrics.dart';

/// The corners of Ant Design's parts, which follow from one radius.
///
/// {@category Theme}
@immutable
class AntCorners with Diagnosticable {
  /// Every radius given.
  const AntCorners({
    required this.xs,
    required this.sm,
    required this.base,
    required this.lg,
    this.fullMaxRadius,
  });

  /// The computer's, from the [radius] of a button.
  factory AntCorners.desktop([double radius = 6]) => AntCorners(
    xs: radius >= 6
        ? 2
        : radius >= 2
        ? 1
        : radius,
    sm: switch (radius) {
      >= 16 => 8,
      >= 14 => 7,
      >= 8 => 6,
      >= 7 => 5,
      >= 5 => 4,
      _ => radius,
    },
    base: radius,
    lg: switch (radius) {
      >= 16 => 16,
      >= 6 => radius + 2,
      >= 5 => radius + 1,
      _ => radius,
    },
  );

  /// The phone's, as much rounder or squarer than usual as a computer's button
  /// of [radius] is.
  factory AntCorners.mobile([double radius = 6]) => AntCorners(
    xs: radius / 3,
    sm: radius * 2 / 3,
    base: radius * 2 / 3,
    lg: radius * 4 / 3,
  );

  /// The smallest: an arrow's tip, a phone's segments and tags. 2.
  final double xs;

  /// A small button, a check box, a row of a menu, a tag: 4.
  final double sm;

  /// A button, a field: 6, on a phone 4.
  final double base;

  /// A card, a menu, a dialog, a large button: 8.
  final double lg;

  /// The most a round end's corner may be: a round button's, a floating
  /// button's and a badge's. Null, as the makers have it: half their height,
  /// however tall they are.
  ///
  /// Under 24 the corners with a number of their own, a key's cap, the ends of a
  /// code's field, shrink alike: at 12 they have half of theirs, at 0 none.
  final double? fullMaxRadius;

  /// These with the values given changed.
  AntCorners copyWith({
    double? xs,
    double? sm,
    double? base,
    double? lg,
    double? fullMaxRadius,
  }) => AntCorners(
    xs: xs ?? this.xs,
    sm: sm ?? this.sm,
    base: base ?? this.base,
    lg: lg ?? this.lg,
    fullMaxRadius: fullMaxRadius ?? this.fullMaxRadius,
  );

  /// The corner of a control of [size].
  double of(AntSize size) => switch (size) {
    AntSize.small => sm,
    AntSize.middle => base,
    AntSize.large => lg,
  };

  List<double?> get _all => [xs, sm, base, lg, fullMaxRadius];

  /// Between [a] and [b].
  static AntCorners lerp(AntCorners a, AntCorners b, double t) => a == b
      ? a
      : AntCorners(
          xs: lerpDouble(a.xs, b.xs, t)!,
          sm: lerpDouble(a.sm, b.sm, t)!,
          base: lerpDouble(a.base, b.base, t)!,
          lg: lerpDouble(a.lg, b.lg, t)!,
          fullMaxRadius: a.fullMaxRadius != null && b.fullMaxRadius != null
              ? lerpDouble(a.fullMaxRadius, b.fullMaxRadius, t)
              : (t < 0.5 ? a : b).fullMaxRadius,
        );

  @override
  bool operator ==(Object other) =>
      other is AntCorners && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('xs', xs))
      ..add(DoubleProperty('sm', sm))
      ..add(DoubleProperty('base', base))
      ..add(DoubleProperty('lg', lg))
      ..add(DoubleProperty('fullMaxRadius', fullMaxRadius, defaultValue: null));
  }
}

/// How far a piece stands over the page.
///
/// {@category Surfaces}
enum AntElevation {
  /// On the page: no shadow.
  none([]),

  /// Just off it: a card without a line, the chosen piece of a segmented
  /// control.
  low([(1, 2, 0, 0.05), (1, 6, -1, 0.03), (2, 4, 0, 0.03)]),

  /// A card under a pointer.
  card([(1, 2, -2, 0.16), (3, 6, 0, 0.12), (5, 12, 4, 0.09)]),

  /// A menu, a dialog, a message.
  floating([(6, 16, 0, 0.08), (3, 6, -4, 0.12), (9, 28, 8, 0.05)]),

  /// A phone's popover: the same on every side.
  popover([(0, 30, 0, 0.2)]),

  /// The chosen piece of a phone's segmented control.
  thumb([(2, 8, -2, 0.05), (1, 4, -1, 0.07), (0, 1, 0, 0.08)]);

  const AntElevation(this._layers);

  // How far down, how soft, how much wider than the piece, how strong.
  final List<(double, double, double, double)> _layers;

  /// Its layers of shadow. On a dark page they are a faint light, so that the
  /// piece's own ground does the work.
  List<BoxShadow> shadows({required bool isDark}) => [
    for (final (y, blur, spread, share) in _layers)
      BoxShadow(
        color: this == popover
            ? Color.fromRGBO(51, 51, 51, share)
            : this == thumb || !isDark
            ? Color.fromRGBO(0, 0, 0, share)
            : Color.fromRGBO(255, 255, 255, share * 0.2),
        offset: Offset(0, y),
        // A browser's blur is twice the softness of the shadow's edge; Flutter
        // counts it by another rule.
        blurRadius: math.max(0.01, (blur / 2 - 0.5) / 0.57735),
        spreadRadius: spread,
      ),
  ];
}
