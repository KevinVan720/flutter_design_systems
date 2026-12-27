import 'package:flutter/widgets.dart';

// Not exported.

/// Lets the piece in [child] come in with [opacity].
///
/// Glass shows nothing behind it inside a layer of its own opacity, so the
/// first `HyperSurface` in [child] fades by itself, and what stands on it as
/// any widget does.
class HyperFading extends InheritedWidget {
  /// [child] at [opacity].
  const HyperFading({super.key, required this.opacity, required super.child});

  /// How much of it shows; null where nothing fades.
  final Animation<double>? opacity;

  /// The opacity a piece at [context] has to take.
  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperFading>()?.opacity;

  @override
  bool updateShouldNotify(HyperFading old) => opacity != old.opacity;
}
