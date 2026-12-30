import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Tells a button in a text field how high it can be at most.
class ApplianceInField extends InheritedWidget {
  /// Sets the largest height, [most], for the buttons in [child].
  const ApplianceInField({super.key, required this.most, required super.child});

  /// The largest height of a button.
  final double most;

  /// [height], or the largest height that the field round [context] allows.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<ApplianceInField>()?.most ??
        height,
  );

  @override
  bool updateShouldNotify(ApplianceInField old) => most != old.most;
}
