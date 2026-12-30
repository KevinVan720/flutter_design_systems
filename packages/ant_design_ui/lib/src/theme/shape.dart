import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'metrics.dart';

/// The radii of the corners, all made from one.
///
/// {@category Theme}
@immutable
class AntCorners with Diagnosticable {
  /// Corners with every radius given.
  const AntCorners({
    required this.xs,
    required this.sm,
    required this.base,
    required this.lg,
    this.fullMaxRadius,
  });

  /// The corners of a desktop, from the [radius] of a button there.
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

  /// The corners of a phone, from the [radius] of a button on a desktop.
  factory AntCorners.mobile([double radius = 6]) => AntCorners(
    xs: radius / 3,
    sm: radius * 2 / 3,
    base: radius * 2 / 3,
    lg: radius * 4 / 3,
  );

  /// The smallest, 2: the tip of an arrow, and tags and segments on a phone.
  final double xs;

  /// A small button, a checkbox, a row in a menu or a tag: 4.
  final double sm;

  /// A button or a field: 6, on a phone 4.
  final double base;

  /// A card, a menu, a dialog or a large button: 8.
  final double lg;

  /// The largest radius of round ends, such as those of a round button, a
  /// floating button and a badge; null for half their height.
  ///
  /// Below 24, the corners of a key and of a field for a code shrink with it.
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

  /// The radius of a control of [size].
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

/// The height of a surface above the page, which its shadow shows.
///
/// {@category Surfaces}
enum AntElevation {
  /// On the page, without a shadow.
  none([]),

  /// A card without a border, and the selected segment.
  low([(1, 2, 0, 0.05), (1, 6, -1, 0.03), (2, 4, 0, 0.03)]),

  /// A hovered card.
  card([(1, 2, -2, 0.16), (3, 6, 0, 0.12), (5, 12, 4, 0.09)]),

  /// A menu, a dialog or a message.
  floating([(6, 16, 0, 0.08), (3, 6, -4, 0.12), (9, 28, 8, 0.05)]),

  /// A popover on a phone.
  popover([(0, 30, 0, 0.2)]),

  /// The selected segment on a phone.
  thumb([(2, 8, -2, 0.05), (1, 4, -1, 0.07), (0, 1, 0, 0.08)]);

  const AntElevation(this._layers);

  // How far down, how soft, how much wider than the piece, how strong.
  final List<(double, double, double, double)> _layers;

  /// The shadows. In dark mode most are a faint light.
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
