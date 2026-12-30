import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../theme.dart';

/// Changes the opacity of its [child] smoothly, or at once under Reduce Motion.
/// The child always stays in the tree, so that it keeps its state. For
/// Frosted's own components.
class FrostedFade extends StatelessWidget {
  /// Shows [child] with [opacity].
  const FrostedFade({required this.opacity, required this.child, super.key});

  /// The opacity.
  final double opacity;

  /// What is shown.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = FrostedMotion.of(context);
    return AnimatedOpacity(
      opacity: opacity,
      duration: motion.fast,
      curve: motion.curve,
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('opacity', opacity));
  }
}

/// Makes a disabled [child] pale. Inside another one it does nothing, so that a
/// control in a disabled row isn't made pale twice. For Frosted's own
/// components.
class FrostedDim extends StatelessWidget {
  /// Makes [child] pale when it is [off].
  const FrostedDim({required this.child, this.off = true, super.key});

  /// Whether it is disabled.
  final bool off;

  /// What is shown.
  final Widget child;

  /// Whether something above [context] is pale already.
  static bool inDimmed(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Dimmed>()?.off ?? false;

  @override
  Widget build(BuildContext context) {
    final above = inDimmed(context);
    return FrostedFade(
      opacity: off && !above ? FrostedChromeMetrics.disabledOpacity : 1,
      child: _Dimmed(off: off || above, child: child),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('off', off));
  }
}

class _Dimmed extends InheritedWidget {
  const _Dimmed({required this.off, required super.child});

  /// Whether its child is pale.
  final bool off;

  @override
  bool updateShouldNotify(_Dimmed oldWidget) => oldWidget.off != off;
}

/// Builds with a [value] that changes smoothly, or at once under Reduce Motion,
/// as the colour of a text when its control is pressed. For Frosted's own
/// components.
class FrostedEase<T extends Object> extends StatelessWidget {
  /// Changes smoothly to [value].
  const FrostedEase({
    required this.value,
    required this.lerp,
    required this.builder,
    super.key,
  });

  /// The value to reach.
  final T value;

  /// Mixes two values.
  final T Function(T a, T b, double t) lerp;

  /// Builds with the value at the moment.
  final Widget Function(BuildContext context, T value) builder;

  /// Mixes two text styles.
  static TextStyle textStyle(TextStyle a, TextStyle b, double t) =>
      TextStyle.lerp(a, b, t)!;

  /// Mixes two colours with their text styles.
  static (Color, TextStyle) colorAndTextStyle(
    (Color, TextStyle) a,
    (Color, TextStyle) b,
    double t,
  ) => (Color.lerp(a.$1, b.$1, t)!, TextStyle.lerp(a.$2, b.$2, t)!);

  @override
  Widget build(BuildContext context) {
    final motion = FrostedMotion.of(context);
    return TweenAnimationBuilder<T>(
      tween: _LerpTween<T>(value, lerp),
      duration: motion.fast,
      curve: motion.curve,
      builder: (context, shown, _) => builder(context, shown),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        ObjectFlagProperty<T Function(T a, T b, double t)>.has('lerp', lerp),
      )
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T value)>.has(
          'builder',
          builder,
        ),
      );
  }
}

class _LerpTween<T extends Object> extends Tween<T> {
  _LerpTween(T end, this.between) : super(end: end);

  final T Function(T a, T b, double t) between;

  @override
  T lerp(double t) => between(begin!, end!, t);
}
