import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Limits the height of a button inside a field.
class PixelInField extends InheritedWidget {
  /// Limits the buttons in [child] to [most].
  const PixelInField({super.key, required this.most, required super.child});

  /// The largest height of a button, in art pixels.
  final int most;

  /// [height], or less when the field above [context] has less space.
  static int heightOf(BuildContext context, int height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<PixelInField>()?.most ?? height,
  );

  @override
  bool updateShouldNotify(PixelInField old) => most != old.most;
}
