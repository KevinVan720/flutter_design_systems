import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Limits the height of a button inside a text field, so that it doesn't touch the edge of the field. A finger can
/// still press the whole height. Not exported.
class FrostedInField extends InheritedWidget {
  /// Limits the buttons in [child] to a height of [most].
  const FrostedInField({super.key, required this.most, required super.child});

  /// The greatest height of a button.
  final double most;

  /// The [height] of a button at [context], at most what the field has room for.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<FrostedInField>()?.most ??
        height,
  );

  @override
  bool updateShouldNotify(FrostedInField old) => most != old.most;
}
