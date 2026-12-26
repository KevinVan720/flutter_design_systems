import 'package:flutter/widgets.dart';

/// How long the swap under it waits before its pieces leave and come,
/// where several change one after the other. Its size doesn't wait.
class SwapWait extends InheritedWidget {
  /// Makes the swap in [child] wait for [duration].
  const SwapWait({super.key, required this.duration, required super.child});

  /// The time from the change to the first movement.
  final Duration duration;

  /// The wait at [context]; zero where there is none.
  static Duration of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SwapWait>()?.duration ??
      Duration.zero;

  // Read as a swap changes, so none is built again for it.
  @override
  bool updateShouldNotify(SwapWait oldWidget) => false;
}
