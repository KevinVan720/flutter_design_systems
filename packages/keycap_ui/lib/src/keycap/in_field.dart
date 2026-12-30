import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Tells a button in a text field how high it can be at most.
class KeycapInField extends InheritedWidget {
  /// Sets the largest height, [most], for the buttons in [child].
  const KeycapInField({super.key, required this.most, required super.child});

  /// The largest height of a button.
  final double most;

  /// [height], or the largest height that the field round [context] allows.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<KeycapInField>()?.most ?? height,
  );

  /// The space after a button at the end of a field [field] high: the same as
  /// above and below it. [button] is its height by itself, [target] the width
  /// that can be pressed when that is more.
  static double endOf(double field, double button, {double target = 0}) {
    final face = math.min(button, field - 8);
    return math.max(0, (field - math.max(face, target)) / 2);
  }

  @override
  bool updateShouldNotify(KeycapInField old) => most != old.most;
}
