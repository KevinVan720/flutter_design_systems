import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Tells a button beside the text of a field how high it may be, so that it keeps clear of the edge. It can still be
/// pressed over the whole height of the field. Not exported.
class StudioInField extends InheritedWidget {
  /// Marks [child] as the content of a field with room for a button of [most].
  const StudioInField({super.key, required this.most, required super.child});

  /// The largest height of a button.
  final double most;

  /// The height of a button that is [height] by itself, or less when the field round [context] has less room.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<StudioInField>()?.most ?? height,
  );

  @override
  bool updateShouldNotify(StudioInField old) => most != old.most;
}
