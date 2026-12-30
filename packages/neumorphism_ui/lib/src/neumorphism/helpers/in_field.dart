import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Round what stands beside a field's words: a button in it is at most [most] high,
/// so that it stands clear of the field's edge. A finger reaches it from edge to
/// edge all the same. Not exported.
class NeumorphicInField extends InheritedWidget {
  /// Round [child], in a field with room for a button of [most].
  const NeumorphicInField({
    super.key,
    required this.most,
    required super.child,
  });

  /// A button's greatest height.
  final double most;

  /// [height], a button's own, or what the field round [context] has room for.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<NeumorphicInField>()?.most ??
        height,
  );

  @override
  bool updateShouldNotify(NeumorphicInField old) => most != old.most;
}
