import 'package:flutter/widgets.dart';

/// How thick the lines of the icons under it are where they don't say: a part
/// that shows an icon large draws it finer. Not exported.
class HyperIconWeight extends InheritedWidget {
  /// Icons of [weight] in [child].
  const HyperIconWeight({
    super.key,
    required this.weight,
    required super.child,
  });

  /// In the units of an icon's box.
  final double weight;

  /// The one over [context]; 1.75 without any.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperIconWeight>()?.weight ??
      1.75;

  @override
  bool updateShouldNotify(HyperIconWeight old) => weight != old.weight;
}
