import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How the end of a list gives way under a finger: less and less the further it
/// is pulled, up to a third of the page, and back on a spring that doesn't
/// swing.
///
/// {@category App}
class HyperScrollPhysics extends BouncingScrollPhysics {
  /// The look's own end of a list.
  const HyperScrollPhysics({super.parent});

  @override
  HyperScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      HyperScrollPhysics(parent: buildParent(ancestor));

  // Pulled by x of the page the list has gone x - x² + x³/3; this is how far
  // it goes for the next bit, told by how far it has gone.
  @override
  double frictionFactor(double overscrollFraction) =>
      math.pow(math.max(0, 1 - 3 * overscrollFraction), 2 / 3).toDouble();

  static final SpringDescription _back = rawSpring(
    dampingRatio: 1,
    stiffness: 246.7,
  );
  static final SpringDescription _backSlow = rawSpring(
    dampingRatio: 1,
    stiffness: 130.5,
  );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final tolerance = toleranceFor(position);
    if (velocity.abs() < tolerance.velocity && !position.outOfRange) {
      return null;
    }
    return _GivesWay(
      spring: velocity.abs() > 5000 ? _backSlow : _back,
      position: position.pixels,
      velocity: velocity,
      leadingExtent: position.minScrollExtent,
      trailingExtent: position.maxScrollExtent,
      tolerance: tolerance,
      constantDeceleration: 0,
    );
  }
}

// A wheel asks where its rows come to rest, at a time without end. A spring
// that doesn't swing has no answer to that but NaN: they rest at the end.
class _GivesWay extends BouncingScrollSimulation {
  _GivesWay({
    required super.position,
    required super.velocity,
    required super.leadingExtent,
    required super.trailingExtent,
    required super.spring,
    required super.tolerance,
    required super.constantDeceleration,
  }) : _end =
           position > trailingExtent ||
               position >= leadingExtent && velocity > 0
           ? trailingExtent
           : leadingExtent;

  final double _end;

  @override
  double x(double time) {
    final at = super.x(time);
    return at.isNaN ? _end : at;
  }
}
