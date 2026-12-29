import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Android's stretch at the end of a list, felt as Flutter's
/// ([StretchingOverscrollIndicator]) and drawn by a transform alone.
///
/// Flutter draws the stretched list as a picture of its own. A pane of glass in
/// such a picture sees nothing of the page behind it.
class FrostedStretch extends StatefulWidget {
  /// Stretches [child], a scroll view that runs in [axisDirection].
  const FrostedStretch({
    required this.axisDirection,
    required this.child,
    this.clipBehavior = Clip.hardEdge,
    super.key,
  });

  /// Which way the scroll view runs.
  final AxisDirection axisDirection;

  /// How the stretched list is held to its place.
  final Clip clipBehavior;

  /// The scroll view.
  final Widget child;

  @override
  State<FrostedStretch> createState() => _FrostedStretchState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AxisDirection>('axisDirection', axisDirection))
      ..add(EnumProperty<Clip>('clipBehavior', clipBehavior));
  }
}

class _FrostedStretchState extends State<FrostedStretch>
    with SingleTickerProviderStateMixin {
  // How far the list is stretched, as a share of its size: under 0 at its head,
  // over 0 at its end.
  late final AnimationController _stretch = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );

  // How far the finger went past the end, and how far the list was stretched
  // when it caught it springing back.
  double _pulled = 0, _caught = 0;

  // Android's EdgeEffect, at the pace Flutter gives it.
  static const double _intensity = 0.016, _pace = 0.8;
  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: math.pow(24.657 * _pace, 2).toDouble(),
    ratio: 0.98,
  );

  @override
  void dispose() {
    _stretch.dispose();
    super.dispose();
  }

  // The list gives way less and less.
  void _pull(double share) {
    if (_stretch.isAnimating) _caught = _stretch.value;
    final far = share.abs();
    _stretch.value =
        share.sign * _intensity * (far + 1 - math.exp(-far * math.e / 0.33)) +
        _caught;
  }

  void _springBack(double speed) {
    _stretch
        .animateWith(
          SpringSimulation(_spring, _stretch.value, 0, speed * _pace),
        )
        .then((_) {
          _caught = 0;
          _stretch.value = 0;
        });
  }

  bool _heard(ScrollNotification heard) {
    final metrics = heard.metrics;
    if (heard.depth != 0 ||
        metrics.axis != axisDirectionToAxis(widget.axisDirection)) {
      return false;
    }
    switch (heard) {
      case OverscrollNotification(:final overscroll, :final velocity):
        final asks = OverscrollIndicatorNotification(leading: overscroll < 0)
          ..dispatch(context);
        // A list that is pulled down to load anew stays as it is.
        // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
        if (!asks.accepted) return false;
        _pulled += overscroll;
        if (velocity != 0) {
          _springBack((velocity / 3000).clamp(-1.25, 1.25));
        } else if (heard.dragDetails != null) {
          _pull((_pulled / metrics.viewportDimension).clamp(-1.0, 1.0));
        }
      case ScrollStartNotification():
        _pulled = 0;
      case ScrollUpdateNotification() || ScrollEndNotification():
        _pulled = 0;
        final speed = heard is ScrollEndNotification
            ? heard.dragDetails?.primaryVelocity ?? 0.0
            : 0.0;
        if (!_stretch.isAnimating && (speed != 0 || _stretch.value != 0)) {
          final back = axisDirectionIsReversed(metrics.axisDirection);
          _springBack(((back ? speed : -speed) / 6000).clamp(-0.5, 0.5));
        }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final flat = axisDirectionToAxis(widget.axisDirection) == Axis.horizontal;
    final back = axisDirectionIsReversed(widget.axisDirection);
    return NotificationListener<ScrollNotification>(
      onNotification: _heard,
      child: ListenableBuilder(
        listenable: _stretch,
        builder: (context, child) {
          final by = _stretch.value.clamp(-1.0, 1.0);
          final size = 1 + by.abs();
          // The end the finger is at stays where it is.
          final atStart = back ? by > 0 : by < 0;
          return ClipRect(
            clipBehavior: by == 0 ? Clip.none : widget.clipBehavior,
            child: Transform.scale(
              scaleX: flat ? size : 1,
              scaleY: flat ? 1 : size,
              alignment: switch ((flat, atStart)) {
                (true, true) => Alignment.centerLeft,
                (true, false) => Alignment.centerRight,
                (false, true) => Alignment.topCenter,
                (false, false) => Alignment.bottomCenter,
              },
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
