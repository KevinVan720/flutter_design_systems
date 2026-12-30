/// Springs, and widgets that animate with them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/motion/baked_motion.dart';
import 'internal/tokens/keys.g.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawMotionPolicy,
        RawSpringDrive,
        rawSpringSimulation,
        rawSpringTolerance;

export 'internal/tokens/keys.g.dart' show ExpressiveMotionKey;

/// How fast a spring is.
enum ExpressiveMotionSpeed {
  /// For small things and quick answers, such as a press.
  fast,

  /// For most changes.
  normal,

  /// For large surfaces and long ways, such as a sheet.
  slow,
}

/// The motion of a theme: its springs, and whether to move at all.
@immutable
class ExpressiveMotion with Diagnosticable {
  /// The springs of [scheme]. [mode] says whether to move at all.
  const ExpressiveMotion({
    required this.scheme,
    this.mode = RawMotionMode.full,
  });

  /// The motion to use at [context]: the theme's, or none with Reduce Motion
  /// on.
  ///
  /// An [ExpressiveStandardMotion] and a `RawMotionScope` around it count too.
  factory ExpressiveMotion.of(BuildContext context) {
    final scheme = context.expressiveTheme.motion.scheme;
    return ExpressiveMotion(
      // A theme with no motion keeps none inside a Standard subtree.
      scheme:
          scheme != ExpressiveMotionScheme.none &&
              ExpressiveStandardMotion.pinnedAt(context)
          ? ExpressiveMotionScheme.standard
          : scheme,
      mode: RawMotionScope.of(context),
    );
  }

  /// The springs.
  final ExpressiveMotionScheme scheme;

  /// Whether to move. When reduced, every change happens at once, as when off.
  final RawMotionMode mode;

  /// Whether to hold still, as with Reduce Motion on.
  bool get reduceMotion => mode != RawMotionMode.full;

  /// A copy with some of the values replaced.
  ///
  /// ```dart
  /// context.expressiveTheme.motion.copyWith(scheme: ExpressiveMotionScheme.standard)
  /// ```
  ExpressiveMotion copyWith({
    ExpressiveMotionScheme? scheme,
    RawMotionMode? mode,
  }) =>
      ExpressiveMotion(scheme: scheme ?? this.scheme, mode: mode ?? this.mode);

  /// [a] in the first half, and [b] in the second.
  static ExpressiveMotion lerp(
    ExpressiveMotion a,
    ExpressiveMotion b,
    double t,
  ) => t < .5 ? a : b;

  /// What Reduce Motion does: every change happens at once.
  RawMotionPolicy get policy => RawMotionPolicy(
    mode: mode == RawMotionMode.full ? RawMotionMode.full : RawMotionMode.off,
  );

  /// The spring for [key], whatever Reduce Motion says.
  RawSpringMotion tokenOf(ExpressiveMotionKey key) {
    final token = expressiveSpringTokenOf(scheme, key);
    return RawSpringMotion(
      dampingRatio: token.dampingRatio,
      stiffness: token.stiffness,
    );
  }

  /// Whether [key] is for moving or resizing. The others are for fading and for
  /// colours.
  static bool isSpatial(ExpressiveMotionKey key) => expressiveIsSpatialKey(key);

  /// The spring for [key]. With Reduce Motion on, it ends at once.
  SpringDescription spring(ExpressiveMotionKey key) {
    final token = expressiveSpringTokenOf(scheme, key);
    return expressiveIsSpatialKey(key)
        ? policy.spatial(
            dampingRatio: token.dampingRatio,
            stiffness: token.stiffness,
          )
        : policy.effects(
            dampingRatio: token.dampingRatio,
            stiffness: token.stiffness,
          );
  }

  /// The spring for moving and resizing at [speed].
  SpringDescription spatial([
    ExpressiveMotionSpeed speed = ExpressiveMotionSpeed.normal,
  ]) => spring(switch (speed) {
    ExpressiveMotionSpeed.fast => ExpressiveMotionKey.fastSpatial,
    ExpressiveMotionSpeed.normal => ExpressiveMotionKey.defaultSpatial,
    ExpressiveMotionSpeed.slow => ExpressiveMotionKey.slowSpatial,
  });

  /// The spring for fading and for colours at [speed].
  SpringDescription effects([
    ExpressiveMotionSpeed speed = ExpressiveMotionSpeed.normal,
  ]) => spring(switch (speed) {
    ExpressiveMotionSpeed.fast => ExpressiveMotionKey.fastEffects,
    ExpressiveMotionSpeed.normal => ExpressiveMotionKey.defaultEffects,
    ExpressiveMotionSpeed.slow => ExpressiveMotionKey.slowEffects,
  });

  /// Moves or resizes small things.
  SpringDescription get fastSpatial => spring(ExpressiveMotionKey.fastSpatial);

  /// Moves or resizes most things.
  SpringDescription get defaultSpatial =>
      spring(ExpressiveMotionKey.defaultSpatial);

  /// Moves or resizes large things.
  SpringDescription get slowSpatial => spring(ExpressiveMotionKey.slowSpatial);

  /// Fades or colours small things.
  SpringDescription get fastEffects => spring(ExpressiveMotionKey.fastEffects);

  /// Fades or colours most things.
  SpringDescription get defaultEffects =>
      spring(ExpressiveMotionKey.defaultEffects);

  /// Fades or colours large things.
  SpringDescription get slowEffects => spring(ExpressiveMotionKey.slowEffects);

  @override
  bool operator ==(Object other) =>
      other is ExpressiveMotion && other.scheme == scheme && other.mode == mode;

  @override
  int get hashCode => Object.hash(scheme, mode);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ExpressiveMotionScheme>('scheme', scheme))
      ..add(
        EnumProperty<RawMotionMode>(
          'mode',
          mode,
          defaultValue: RawMotionMode.full,
        ),
      );
  }
}

/// Reads the motion as `context.expressiveMotion`.
extension ExpressiveMotionContext on BuildContext {
  /// The motion to use here, as [ExpressiveMotion.of].
  ExpressiveMotion get expressiveMotion => ExpressiveMotion.of(this);
}

/// Gives [child] the calmer springs of [ExpressiveMotionScheme.standard], such
/// as for a long list of settings.
class ExpressiveStandardMotion extends InheritedTheme {
  /// Gives [child] the calmer springs.
  const ExpressiveStandardMotion({required super.child, super.key});

  /// Whether there is one around [context].
  static bool pinnedAt(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExpressiveStandardMotion>() !=
      null;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ExpressiveStandardMotion(child: child);

  @override
  bool updateShouldNotify(ExpressiveStandardMotion oldWidget) => false;
}

/// A value between two others, where 0 is `a` and 1 is `b`. A spring can go
/// past 1.
typedef ExpressiveLerp<T> = T Function(T a, T b, double t);

/// A number that moves to each new [value] on a spring.
class ExpressiveSpringValue extends StatefulWidget {
  /// Moves to [value] and gives [builder] each number on the way.
  const ExpressiveSpringValue({
    required this.value,
    required this.motion,
    required this.builder,
    this.token,
    this.child,
    super.key,
  });

  /// The number to move to. The first one shows at once.
  final double value;

  /// The spring.
  final ExpressiveMotionKey motion;

  /// A motion to use instead of the spring, such as one from a style.
  final RawMotion? token;

  /// Builds the content with the current number.
  final ValueWidgetBuilder<double> builder;

  /// Given to [builder] as it is.
  final Widget? child;

  @override
  State<ExpressiveSpringValue> createState() => _ExpressiveSpringValueState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(EnumProperty<ExpressiveMotionKey>('motion', motion))
      ..add(DiagnosticsProperty<RawMotion>('token', token, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueWidgetBuilder<double>>.has('builder', builder),
      );
  }
}

class _ExpressiveSpringValueState extends State<ExpressiveSpringValue>
    with SingleTickerProviderStateMixin {
  // An unchanged surface needs no ticker or animation element. Keep the
  // builder at one stable position when its first animation starts.
  AnimationController? _controller;

  void _tick() => setState(() {});

  @override
  void didUpdateWidget(ExpressiveSpringValue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      final controller = _controller ??= AnimationController.unbounded(
        vsync: this,
        value: oldWidget.value,
      )..addListener(_tick);
      final token = widget.token;
      if (token != null) {
        token.drive(
          controller,
          widget.value,
          mode: ExpressiveMotion.of(context).policy.mode,
          effects: !ExpressiveMotion.isSpatial(widget.motion),
        );
      } else {
        controller.springTo(
          widget.value,
          ExpressiveMotion.of(context).spring(widget.motion),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _controller?.value ?? widget.value, widget.child);
}

/// A value of any kind that moves to each new [value] on a spring.
class ExpressiveSpringTween<T> extends StatefulWidget {
  /// Moves to [value] and gives [builder] each value on the way.
  const ExpressiveSpringTween({
    required this.value,
    required this.motion,
    required this.lerp,
    required this.builder,
    this.token,
    this.child,
    super.key,
  });

  /// The value to move to. The first one shows at once.
  final T value;

  /// The spring.
  final ExpressiveMotionKey motion;

  /// A motion to use instead of the spring, such as one from a style.
  final RawMotion? token;

  /// Finds the values on the way.
  final ExpressiveLerp<T> lerp;

  /// Builds the content with the current value.
  final ValueWidgetBuilder<T> builder;

  /// Given to [builder] as it is.
  final Widget? child;

  @override
  State<ExpressiveSpringTween<T>> createState() =>
      _ExpressiveSpringTweenState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(EnumProperty<ExpressiveMotionKey>('motion', motion))
      ..add(DiagnosticsProperty<RawMotion>('token', token, defaultValue: null))
      ..add(ObjectFlagProperty<ExpressiveLerp<T>>.has('lerp', lerp))
      ..add(ObjectFlagProperty<ValueWidgetBuilder<T>>.has('builder', builder));
  }
}

class _ExpressiveSpringTweenState<T> extends State<ExpressiveSpringTween<T>>
    with SingleTickerProviderStateMixin {
  AnimationController? _progress;
  late T _from = widget.value;
  late T _to = widget.value;

  T get _current =>
      _progress == null ? _to : widget.lerp(_from, _to, _progress!.value);

  void _tick() => setState(() {});

  @override
  void didUpdateWidget(ExpressiveSpringTween<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _to) {
      _from = _current;
      _to = widget.value;
      final progress = _progress ??= AnimationController.unbounded(
        vsync: this,
        value: 1,
      )..addListener(_tick);
      progress.value = 0;
      final token = widget.token;
      if (token != null) {
        token.drive(
          progress,
          1,
          mode: ExpressiveMotion.of(context).policy.mode,
          effects: !ExpressiveMotion.isSpatial(widget.motion),
        );
      } else {
        progress.springTo(
          1,
          ExpressiveMotion.of(context).spring(widget.motion),
          velocity: 0,
        );
      }
    }
  }

  @override
  void dispose() {
    _progress?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _current, widget.child);
}

Color _lerpColor(Color a, Color b, double t) => Color.lerp(a, b, t)!;

Size _lerpSize(Size a, Size b, double t) => Size.lerp(a, b, t)!;

ShapeBorder _lerpShape(ShapeBorder a, ShapeBorder b, double t) =>
    ShapeBorder.lerp(a, b, t)!;

/// A colour that changes to each new [value] on a spring.
class ExpressiveSpringColor extends ExpressiveSpringTween<Color> {
  /// Changes to [value] and gives [builder] each colour on the way.
  const ExpressiveSpringColor({
    required super.value,
    required super.motion,
    required super.builder,
    super.token,
    super.child,
    super.key,
  }) : super(lerp: _lerpColor);
}

/// A size that changes to each new [value] on a spring.
class ExpressiveSpringSize extends ExpressiveSpringTween<Size> {
  /// Changes to [value] and gives [builder] each size on the way.
  const ExpressiveSpringSize({
    required super.value,
    required super.motion,
    required super.builder,
    super.token,
    super.child,
    super.key,
  }) : super(lerp: _lerpSize);
}

/// A shape that changes to each new [value] on a spring.
///
/// It is for corners. For Material's special shapes use an [ExpressiveMorph].
class ExpressiveSpringShape extends ExpressiveSpringTween<ShapeBorder> {
  /// Changes to [value] and gives [builder] each shape on the way.
  const ExpressiveSpringShape({
    required super.value,
    required super.motion,
    required super.builder,
    super.token,
    super.child,
    super.key,
  }) : super(lerp: _lerpShape);
}
