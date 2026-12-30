/// How a widget comes and goes in Claymorphism.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shows [child] as [presence] goes from 0 to 1, while it grows from [from] of
/// its size. It is only visible in the second half, so that of two widgets one
/// is gone before the other comes.
class ClaySettle extends StatelessWidget {
  /// [child], which is smaller while it isn't there.
  const ClaySettle({
    super.key,
    required this.presence,
    required this.child,
    this.from = 0.8,
    this.alignment = Alignment.center,
  }) : flat = 0;

  /// [child], which is [flat] pixels lower while it isn't there, for a row or a
  /// card.
  const ClaySettle.flat({
    super.key,
    required this.presence,
    required this.child,
    this.flat = 6,
  }) : from = 1,
       alignment = Alignment.center;

  /// How far it is there, from 0 to 1.
  final Animation<double> presence;

  /// Its smallest size, as a share of its full size.
  final double from;

  /// The point that it grows from.
  final AlignmentGeometry alignment;

  /// How much lower it is at first, in pixels.
  final double flat;

  /// The content.
  final Widget child;

  static const Curve _showing = Interval(0.5, 0.8);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    child: child,
    builder: (context, child) {
      final there = presence.value;
      // The half it shows in is the half it swells in.
      final risen = (2 * there - 1).clamp(0.0, 1.2);
      return Opacity(
        opacity: _showing.transform(there.clamp(0.0, 1.0)),
        child: Transform.translate(
          offset: Offset(0, 3 * (1 - risen)),
          child: flat > 0
              ? _Plump(flatter: flat * (1 - risen), child: child)
              : Transform.scale(
                  scale: from + (1 - from) * risen,
                  alignment: alignment,
                  child: child,
                ),
        ),
      );
    },
  );
}

// [child] painted [flatter] pixels lower than it is, about its middle.
class _Plump extends SingleChildRenderObjectWidget {
  const _Plump({required this.flatter, super.child});

  final double flatter;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPlump(flatter);

  @override
  void updateRenderObject(BuildContext context, _RenderPlump renderObject) =>
      renderObject.flatter = flatter;
}

class _RenderPlump extends RenderTransform {
  _RenderPlump(this._flatter)
    : super(transform: Matrix4.identity(), alignment: Alignment.center);

  double _flatter;
  set flatter(double value) {
    if (value == _flatter) return;
    _flatter = value;
    if (hasSize) _press();
  }

  @override
  void performLayout() {
    super.performLayout();
    _press();
  }

  // Never under two thirds of its height, however low it is.
  void _press() {
    final height = size.height;
    final flatter = math.min(_flatter, height / 3);
    transform = Matrix4.diagonal3Values(
      1,
      height <= 0 ? 1 : 1 - flatter / height,
      1,
    );
  }
}
