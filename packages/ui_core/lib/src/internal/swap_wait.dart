import 'package:flutter/widgets.dart';

/// How long an animated swap waits before it starts.
class SwapWait extends InheritedWidget {
  /// Makes a swap in [child] wait for [duration].
  const SwapWait({super.key, required this.duration, required super.child});

  /// The time until it starts.
  final Duration duration;

  /// The time at [context], or zero.
  static Duration of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SwapWait>()?.duration ??
      Duration.zero;

  // Read as a swap changes, so none is built again for it.
  @override
  bool updateShouldNotify(SwapWait oldWidget) => false;
}
