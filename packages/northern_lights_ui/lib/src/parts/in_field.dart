import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Tells a button inside a field how high it can be.
class AuroraInField extends InheritedWidget {
  /// The greatest height is [most] in [child].
  const AuroraInField({super.key, required this.most, required super.child});

  /// The greatest height of a button.
  final double most;

  /// The smaller of [height] and what the field around [context] has space for.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<AuroraInField>()?.most ?? height,
  );

  /// Whether [context] is in a field.
  static bool isRound(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuroraInField>() != null;

  /// The space after a button at the end of a field [field] high: the same as
  /// above and below it. [button] is its height by itself, [target] the width
  /// that can be pressed when that is more.
  static double endOf(double field, double button, {double target = 0}) {
    final face = math.min(button, field - 8);
    return math.max(0, (field - math.max(face, target)) / 2);
  }

  @override
  bool updateShouldNotify(AuroraInField old) => most != old.most;
}
