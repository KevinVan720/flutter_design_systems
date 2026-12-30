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

  @override
  bool updateShouldNotify(AuroraInField old) => most != old.most;
}
