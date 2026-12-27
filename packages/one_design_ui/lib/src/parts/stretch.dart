import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The end of a list under a finger: what is on it gets a little taller, away
/// from the end, and goes back when it is let go.
///
/// `OneScrollBehavior` puts one round every scroll view of a `OneApp`.
///
/// {@category App}
class OneStretch extends StatefulWidget {
  /// Lets [child], a scroll view, give way along [axis].
  const OneStretch({super.key, this.axis = Axis.vertical, required this.child});

  /// Which way it scrolls.
  final Axis axis;

  /// The scroll view.
  final Widget child;

  /// How much taller the scroll view round [context] is now, as a share of its
  /// height: more than 0 pulled down from its top, less than 0 pulled up from
  /// its foot. Null outside one.
  static ValueListenable<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StretchScope>()?.stretch;

  @override
  State<OneStretch> createState() => _OneStretchState();
}

class _OneStretchState extends State<OneStretch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  // How far the finger has gone past the end, in lengths of the page.
  double _pulled = 0;

  static final SpringDescription _back = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 400,
  );

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  bool _scrolled(ScrollNotification note) {
    if (note.depth != 0 || note.metrics.axis != widget.axis) return false;
    if (RawMotionScope.of(context) != RawMotionMode.full) return false;
    final length = note.metrics.viewportDimension;
    if (length <= 0) return false;
    switch (note) {
      case OverscrollNotification(:final velocity) when velocity != 0:
        _release(-velocity / length * 0.07);
      case OverscrollNotification(:final overscroll, :final dragDetails?):
        if (dragDetails.primaryDelta == 0) return false;
        _pulled = (_pulled - overscroll / length).clamp(-1.0, 1.0);
        // Less and less the further it is pulled.
        final x = _pulled.abs();
        _at.value = _pulled.sign * (x - x * x + x * x * x / 3) * 0.25;
      case ScrollEndNotification():
        _release(0);
      case ScrollUpdateNotification() when _pulled != 0:
        _release(0);
      default:
        break;
    }
    return false;
  }

  void _release(double speed) {
    _pulled = 0;
    if (_at.value.abs() < 0.0002 && speed == 0) {
      if (!_at.isAnimating) _at.value = 0;
      return;
    }
    if (_at.isAnimating && speed == 0) return;
    _at.animateWith(SpringSimulation(_back, _at.value, 0, speed));
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _scrolled,
        child: _StretchScope(
          stretch: _at,
          child: AnimatedBuilder(
            animation: _at,
            builder: (context, child) {
              final by = _at.value;
              final size = 1 + math.max(by.abs(), 0.0);
              final down = widget.axis == Axis.vertical;
              final still = by.abs() < 0.0002;
              final Alignment from;
              if (down) {
                from = by > 0 ? Alignment.topCenter : Alignment.bottomCenter;
              } else {
                final ltr = Directionality.of(context) == TextDirection.ltr;
                from = (by > 0) == ltr
                    ? Alignment.centerLeft
                    : Alignment.centerRight;
              }
              return ClipRect(
                clipBehavior: still ? Clip.none : Clip.hardEdge,
                child: Transform(
                  transform: Matrix4.diagonal3Values(
                    down || still ? 1.0 : size.toDouble(),
                    down && !still ? size.toDouble() : 1.0,
                    1,
                  ),
                  alignment: from,
                  filterQuality: null,
                  child: child,
                ),
              );
            },
            child: widget.child,
          ),
        ),
      );
}

class _StretchScope extends InheritedWidget {
  const _StretchScope({required this.stretch, required super.child});

  final ValueListenable<double> stretch;

  @override
  bool updateShouldNotify(_StretchScope old) => stretch != old.stretch;
}
