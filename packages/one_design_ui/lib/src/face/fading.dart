import 'package:flutter/widgets.dart';

// Not exported.

/// Lets the piece in [child] come in with [opacity].
///
/// A piece that lets something through shows nothing behind it inside a layer
/// of its own opacity, so the first `OneSurface` in [child] fades by itself,
/// and what stands on it as any widget does.
class OneFading extends InheritedWidget {
  /// [child] at [opacity].
  const OneFading({super.key, required this.opacity, required super.child});

  /// How much of it shows; null where nothing fades.
  final Animation<double>? opacity;

  /// The opacity a piece at [context] has to take.
  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneFading>()?.opacity;

  @override
  bool updateShouldNotify(OneFading old) => opacity != old.opacity;
}

/// [parent] read through [at], for something that shows earlier or later than
/// the rest of it moves. Not exported.
class OneShown extends Animation<double> with AnimationWithParentMixin<double> {
  /// As far there as [at] says of [parent].
  const OneShown(this.parent, this.at);

  @override
  final Animation<double> parent;

  /// What it makes of the parent's value.
  final double Function(double value) at;

  @override
  double get value => at(parent.value).clamp(0.0, 1.0);

  // The same path of the same animation is the same one.
  @override
  bool operator ==(Object other) =>
      other is OneShown && other.parent == parent && other.at == at;

  @override
  int get hashCode => Object.hash(parent, at);
}
