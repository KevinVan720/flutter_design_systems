import 'package:flutter/widgets.dart';

/// The width of the lines of the icons in [child] that don't have one.
class OneIconWeight extends InheritedWidget {
  /// Icons with lines of [weight] in [child].
  const OneIconWeight({super.key, required this.weight, required super.child});

  /// The width, in the units of an icon's box.
  final double weight;

  /// The width at [context], or 1.75.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneIconWeight>()?.weight ??
      1.75;

  @override
  bool updateShouldNotify(OneIconWeight old) => weight != old.weight;
}
