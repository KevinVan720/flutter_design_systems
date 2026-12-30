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

  @override
  bool updateShouldNotify(SpectrumInField old) => most != old.most;
}
