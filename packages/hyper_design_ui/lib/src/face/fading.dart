import 'package:flutter/widgets.dart';

// Not exported.

/// Fades the surface in [child]. Use it in place of an [Opacity], in which
/// glass doesn't show what is behind it.
class HyperFading extends InheritedWidget {
  /// [child] with [opacity].
  const HyperFading({super.key, required this.opacity, required super.child});

  /// The opacity; null for none.
  final Animation<double>? opacity;

  /// The opacity for a surface at [context].
  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperFading>()?.opacity;

  @override
  bool updateShouldNotify(HyperFading old) => opacity != old.opacity;
}
