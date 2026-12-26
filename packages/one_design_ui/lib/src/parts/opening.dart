import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import 'common.dart';

/// A piece that stands over the page and grows out of what opened it as
/// [animation] goes from 0 to 1. Not exported.
class OneOpening extends StatelessWidget {
  /// Opens [child] on a piece with [face].
  const OneOpening({
    super.key,
    required this.part,
    required this.face,
    required this.animation,
    this.from = Alignment.center,
    this.least = 0.86,
    required this.child,
  });

  /// The part it belongs to.
  final OnePart part;

  /// Its face.
  final OneFace face;

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// The point it grows from.
  final Alignment from;

  /// How small it is when it begins.
  final double least;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final piece = OneGround(
      kind: OneGroundKind.card,
      child: part.surface(face, washes: false, child: child),
    );
    final way = animation;
    if (way == null) return piece;
    final grows = RawMotionScope.of(context) == RawMotionMode.full;
    return AnimatedBuilder(
      animation: way,
      builder: (context, piece) {
        final t = way.value;
        return Opacity(
          opacity: (t / 0.6).clamp(0.0, 1.0),
          child: Transform.scale(
            scale: grows ? least + (1 - least) * t : 1,
            alignment: from,
            child: piece,
          ),
        );
      },
      child: piece,
    );
  }
}

/// Where a piece opened as [info] says grows from: the corner next to what
/// opened it. Not exported.
Alignment oneGrowsFrom(RawPopoverInfo info, TextDirection direction) {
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
