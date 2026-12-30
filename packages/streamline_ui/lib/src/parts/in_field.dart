import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Tells a button beside a field's text how high it may be, [most], so that it has space in the field. A finger can
/// still press it from edge to edge. Not exported.
class StreamlineInField extends InheritedWidget {
  /// Stands round [child] in a field with space for a button of [most].
  const StreamlineInField({
    super.key,
    required this.most,
    required super.child,
  });

  /// The largest height of a button.
  final double most;

  /// [height], or less when the field round [context] has less space.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<StreamlineInField>()?.most ??
        height,
  );

  @override
  bool updateShouldNotify(StreamlineInField old) => most != old.most;
}
