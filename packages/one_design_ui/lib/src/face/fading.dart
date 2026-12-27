import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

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

/// How much of what they can let through the pieces in [child] let through now.
/// Not exported.
class OneThrough extends InheritedWidget {
  /// Tells [child] how [far] it is.
  const OneThrough({super.key, required this.far, required super.child});

  /// From 0, nothing, to 1.
  final Animation<double> far;

  /// How far it is for a piece at [context].
  static Animation<double> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneThrough>()?.far ??
      kAlwaysCompleteAnimation;

  @override
  bool updateShouldNotify(OneThrough old) => far != old.far;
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

/// A route whose own fade, the one ui_core gives it under Reduce Motion, is
/// left to the first piece on its page. Not exported.
///
/// In a layer of the route's own opacity that piece would show nothing until
/// the end ([OneFading]).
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

/// The route of a dialog or a command list. Not exported.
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
