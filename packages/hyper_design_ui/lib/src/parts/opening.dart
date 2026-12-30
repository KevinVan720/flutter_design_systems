import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../face/ground.dart';
import 'common.dart';

/// Something above the page that opens with [animation]: it grows from the
/// point [from] to its full size.
class HyperOpening extends StatelessWidget {
  /// Opens [child] on a surface that looks like [face].
  const HyperOpening({
    super.key,
    required this.part,
    required this.face,
    required this.animation,
    this.from = Alignment.center,
    this.least = 0.6,
    required this.child,
  });

  /// The component it belongs to.
  final HyperPart part;

  /// How it looks when it is open.
  final HyperFace face;

  /// How far it is open; null is always open.
  final Animation<double>? animation;

  /// The point it grows from.
  final Alignment from;

  /// Its size at the start, as a share of its full size.
  final double least;

  /// What is on it.
  final Widget child;

  static final Animatable<double> _arrival = _Arrival();

  @override
  Widget build(BuildContext context) {
    final piece = HyperGround(
      kind: HyperGroundKind.glass,
      child: part.surface(face, washes: false, child: child),
    );
    final way = animation;
    if (way == null) return piece;
    final grows = RawMotionScope.of(context) == RawMotionMode.full;
    return HyperFading(
      opacity: way.drive(_arrival),
      child: AnimatedBuilder(
        animation: way,
        builder: (context, piece) => Transform.scale(
          scale: grows ? least + (1 - least) * way.value : 1,
          alignment: from,
          child: piece,
        ),
        child: piece,
      ),
    );
  }
}

// All there before it has its size; a spring may go past its end.
class _Arrival extends Animatable<double> {
  @override
  double transform(double t) => (t / 0.4).clamp(0.0, 1.0);
}

/// The point from which something opened with [info] grows: the corner next to
/// what opened it.
Alignment hyperGrowsFrom(RawPopoverInfo info, TextDirection direction) {
  final place = info.surfaceRect.value;
  final x = place == null || place.width == 0
      ? (direction == TextDirection.ltr ? -1.0 : 1.0)
      : (info.anchorRect.center.dx - place.center.dx) / (place.width / 2);
  final far = x.clamp(-1.0, 1.0);
  return switch (info.side) {
    RawPopoverSide.above => Alignment(far, 1),
    RawPopoverSide.below => Alignment(far, -1),
    _ => Alignment.center,
  };
}
