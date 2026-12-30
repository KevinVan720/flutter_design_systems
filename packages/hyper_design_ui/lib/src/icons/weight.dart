import 'package:flutter/widgets.dart';

/// The width of the lines of the icons in [child] that don't have one.
class HyperIconWeight extends InheritedWidget {
  /// Icons with lines of [weight] in [child].
  const HyperIconWeight({
    super.key,
    required this.weight,
    required super.child,
  });

  /// The width, in the units of an icon's box.
  final double weight;

  /// The width at [context], or 1.75.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperIconWeight>()?.weight ??
      1.75;

  @override
  bool updateShouldNotify(HyperIconWeight old) => weight != old.weight;
}
