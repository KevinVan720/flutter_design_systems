import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../face/ground.dart';
import '../face/outline.dart';
import 'common.dart';

/// Something above the page that opens with [animation]: it grows from the
/// point [from] to its full size.
class OneOpening extends StatelessWidget {
  /// Opens [child] on a surface that looks like [face].
  const OneOpening({
    super.key,
    required this.part,
    required this.face,
    required this.animation,
    this.from = Alignment.center,
    this.least = 0.88,
    this.cuts = false,
    required this.child,
  });

  /// The component it belongs to.
  final OnePart part;

  /// How it looks when it is open.
  final OneFace face;

  /// How far it is open; null is always open.
  final Animation<double>? animation;

  /// The point it grows from.
  final Alignment from;

  /// Its size at the start, as a share of its full size.
  final double least;

  /// Whether its round corners cut what is in it, for rows from side to side.
  final bool cuts;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final piece = OneGround(
      kind: OneGroundKind.card,
      child: part.surface(
        face,
        washes: false,
        child: cuts ? OneCut(face: part.face(face), child: child) : child,
      ),
    );
    final way = animation;
    if (way == null) return piece;
    final grows = RawMotionScope.of(context) == RawMotionMode.full;
    return AnimatedBuilder(
      animation: way,
      builder: (context, piece) => Transform.scale(
        scale: grows ? least + (1 - least) * way.value : 1,
        alignment: from,
        child: piece,
      ),
      child: OneFading(
        // Under Reduce Motion a route fades what it shows.
        opacity: OneFading.maybeOf(context) ?? OneShown(way, _shown),
        child: piece,
      ),
    );
  }

  // Clear about half way through its time.
  static double _shown(double t) => t / 0.95;
}

/// Cuts [child] at the outline of a surface with [face].
class OneCut extends StatelessWidget {
  /// [child] within the corners of [face].
  const OneCut({super.key, required this.face, required this.child});

  /// The surface.
  final OneFace face;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ClipPath(clipper: _Cut(face.radius, face.smooth), child: child);
}

class _Cut extends CustomClipper<Path> {
  const _Cut(this.radius, this.smooth);

  final double radius, smooth;

  @override
  Path getClip(Size size) =>
      OneOutline(Offset.zero & size, radius, smooth: smooth).toPath();

  @override
  bool shouldReclip(_Cut old) => old.radius != radius || old.smooth != smooth;
}

/// The point from which something opened with [info] grows: the corner next to
/// what opened it.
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
