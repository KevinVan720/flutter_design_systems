import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

// Not exported.

/// Fades the surface in [child]. Use it in place of an [Opacity], in which a
/// surface doesn't show what is behind it.
class OneFading extends InheritedWidget {
  /// [child] with [opacity].
  const OneFading({super.key, required this.opacity, required super.child});

  /// The opacity; null for none.
  final Animation<double>? opacity;

  /// The opacity for a surface at [context].
  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneFading>()?.opacity;

  @override
  bool updateShouldNotify(OneFading old) => opacity != old.opacity;
}

/// How much of what they can let through the surfaces in [child] let through at
/// this moment.
class OneThrough extends InheritedWidget {
  /// Tells [child] how [far] it is.
  const OneThrough({super.key, required this.far, required super.child});

  /// From 0, for nothing, to 1.
  final Animation<double> far;

  /// How far it is for a surface at [context].
  static Animation<double> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneThrough>()?.far ??
      kAlwaysCompleteAnimation;

  @override
  bool updateShouldNotify(OneThrough old) => far != old.far;
}

/// [parent] changed by [at], for something that appears earlier or later than
/// the rest.
class OneShown extends Animation<double> with AnimationWithParentMixin<double> {
  /// The value that [at] makes of [parent].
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

/// A route that leaves its fading to the first surface on its page
/// ([OneFading]), so that what is behind that shows through from the start.
mixin OneRouteFade<T> on ModalRoute<T> {
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final built = super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
    return built is FadeTransition
        ? OneFading(opacity: built.opacity, child: child)
        : built;
  }
}

/// The route of a dialog or a command palette.
class OneDialogRoute<T> extends RawModalDialogRoute<T> with OneRouteFade<T> {
  /// Shows what [builder] builds.
  OneDialogRoute({
    required super.builder,
    super.motion,
    super.isAlert,
    super.semanticLabel,
    super.barrierDismissible,
    super.barrierColor,
    super.barrierBuilder,
  });
}
