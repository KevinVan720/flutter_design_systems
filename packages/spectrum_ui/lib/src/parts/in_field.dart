import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Limits the height of a button inside a field.
class SpectrumInField extends InheritedWidget {
  /// Limits the buttons in [child] to [most].
  const SpectrumInField({super.key, required this.most, required super.child});

  /// The greatest height of a button.
  final double most;

  /// [height], or less when the field above [context] has less space.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<SpectrumInField>()?.most ??
        height,
  );

  /// The space after a button at the end of a field [field] high: the same as
  /// above and below it. [button] is its height by itself, [target] the width
  /// that can be pressed when that is more.
  static double endOf(double field, double button, {double target = 0}) {
    final face = math.min(button, field - 8);
    return math.max(0, (field - math.max(face, target)) / 2);
  }

  @override
  bool updateShouldNotify(SpectrumInField old) => most != old.most;
}
