/// Clay giving way: a piece sinks into the page as it goes and swells back up
/// as it comes.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [child] swelling up into its place as [presence] runs from 0 to 1, from
/// [from] of its size. It is there to see only in the second half, so of two
/// pieces changing places one has sunk before the other rises. On a spring
/// that passes 1 it swells a little over its size and settles.
class ClaySettle extends StatelessWidget {
  /// [child], sunk while it isn't there.
  const ClaySettle({
    super.key,
    required this.presence,
    required this.child,
    this.from = 0.8,
    this.alignment = Alignment.center,
  }) : flat = 0;

  /// [child], pressed [flat] pixels flatter while it isn't there: a row or a
  /// card, which plumps up in its place and moves to no side.
  const ClaySettle.flat({
    super.key,
    required this.presence,
    required this.child,
    this.flat = 6,
  }) : from = 1,
       alignment = Alignment.center;

  /// How far it is there.
  final Animation<double> presence;

  /// Its size where it is sunk.
  final double from;

  /// The point it swells from.
  final AlignmentGeometry alignment;

  /// How many pixels flatter it is where it is sunk.
  final double flat;

  /// What swells.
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
