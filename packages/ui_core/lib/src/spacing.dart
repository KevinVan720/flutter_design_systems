import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The grid for the spacing of a design system: each padding and gap is a
/// multiple of [grid].
///
/// The default is 4. For another grid, put a [RawSpacingScope] round the app.
///
/// ```dart
/// RawSpacingScope(spacing: const RawSpacing(grid: 2), child: app)
/// ```
///
/// {@category Layout}
@immutable
class RawSpacing with Diagnosticable {
  /// Spacing in multiples of [grid] pixels.
  const RawSpacing({this.grid = 4})
    : assert(grid > 0, 'a spacing grid is positive');

  /// A grid of 4, used without a [RawSpacingScope].
  static const RawSpacing fallback = RawSpacing();

  /// The smallest step.
  final double grid;

  /// The spacing of the nearest [RawSpacingScope], or else [fallback].
  static RawSpacing of(BuildContext context) => maybeOf(context) ?? fallback;

  /// The spacing of the nearest [RawSpacingScope]; null when there is none.
  static RawSpacing? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawSpacingScope>()?.spacing;

  /// A copy with the given fields replaced.
  RawSpacing copyWith({double? grid}) => RawSpacing(grid: grid ?? this.grid);

  /// Between [a] and [b], for a theme that animates.
  static RawSpacing lerp(RawSpacing a, RawSpacing b, double t) {
    if (identical(a, b)) return a;
    final grid = a.grid + (b.grid - a.grid) * t;
    return RawSpacing(grid: grid > 0 ? grid : math.min(a.grid, b.grid));
  }

  @override
  bool operator ==(Object other) => other is RawSpacing && other.grid == grid;

  @override
  int get hashCode => grid.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('grid', grid, defaultValue: fallback.grid));
  }
}

/// Sets the [RawSpacing] for the widgets below it.
///
/// ```dart
/// RawSpacingScope(
///   spacing: const RawSpacing(grid: 2),
///   child: const Text('App'),
/// )
/// ```
///
/// {@category Layout}
class RawSpacingScope extends InheritedTheme {
  /// Sets [spacing] for [child].
  const RawSpacingScope({
    super.key,
    required this.spacing,
    required super.child,
  });

  /// The spacing.
  final RawSpacing spacing;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RawSpacingScope(spacing: spacing, child: child);

  @override
  bool updateShouldNotify(RawSpacingScope oldWidget) =>
      spacing != oldWidget.spacing;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RawSpacing>('spacing', spacing));
  }
}
