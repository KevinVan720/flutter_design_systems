import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../face/ground.dart';
import 'common.dart';

/// A piece that stands over the page and grows out of what opened it as
/// [animation] goes from 0 to 1. Not exported.
class HyperOpening extends StatelessWidget {
  /// Opens [child] on a piece with [face].
  const HyperOpening({
    super.key,
    required this.part,
    required this.face,
    required this.animation,
    this.from = Alignment.center,
    this.least = 0.6,
    required this.child,
  });

  /// The part it belongs to.
  final HyperPart part;

  /// Its face.
  final HyperFace face;

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// The point it grows from.
  final Alignment from;

  /// How small it is when it begins.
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

/// Where a piece opened as [info] says grows from: the corner next to what
/// opened it. Not exported.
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
