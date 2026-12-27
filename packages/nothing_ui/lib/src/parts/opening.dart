import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import 'common.dart';

// How what stands over a page comes and goes. Not exported.

/// A menu: from four fifths of its size, out of the corner nearest to what
/// opened it.
const RawMotion nothingOpeningMotion = RawMotion.timed(
  duration: Duration(milliseconds: 220),
  reverseDuration: Duration(milliseconds: 160),
  curve: nothingEase,
  reverseCurve: Curves.linear,
);

/// A dialog: from a little larger than it is.
const RawMotion nothingDialogMotion = RawMotion.timed(
  duration: Duration(milliseconds: 400),
  reverseDuration: Duration(milliseconds: 180),
  curve: nothingEase,
  reverseCurve: Curves.easeIn,
);

/// A sheet: up from the edge.
const RawMotion nothingSheetMotion = RawMotion.timed(
  duration: Duration(milliseconds: 420),
  reverseDuration: Duration(milliseconds: 240),
  curve: nothingEase,
  reverseCurve: Cubic(0.4, 0, 1, 0.8),
);

/// A note at the foot of the page.
const RawMotion nothingNoteMotion = RawMotion.timed(
  duration: Duration(milliseconds: 240),
  reverseDuration: Duration(milliseconds: 160),
  curve: nothingEase,
  reverseCurve: Curves.linear,
);

/// A piece that stands over the page and comes with [animation]: it grows or
/// shrinks from [from] of its size to its own, and fades in on the way. Not
/// exported.
class NothingOpening extends StatelessWidget {
  /// Opens [child] on a piece with [face].
  const NothingOpening({
    super.key,
    required this.part,
    required this.face,
    required this.animation,
    this.from = 0.8,
    this.fromAtEnd,
    this.alignment = Alignment.center,
    required this.child,
  });

  /// The part it belongs to.
  final NothingPart part;

  /// Its face.
  final NothingFace face;

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// Its size when it starts to open.
  final double from;

  /// Its size when it has closed; its own when null, so that it only fades.
  final double? fromAtEnd;

  /// What stays in its place while it grows.
  final AlignmentGeometry alignment;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final piece = NothingSurface(face: part.face(face), child: child);
    final way = animation;
    if (way == null) return piece;
    return FadeTransition(
      opacity: way.drive(CurveTween(curve: const Interval(0, 0.9))),
      child: rawReduceMotionOf(context)
          ? piece
          : AnimatedBuilder(
              animation: way,
              child: piece,
              builder: (context, child) {
                final start = way.status == AnimationStatus.reverse
                    ? fromAtEnd ?? 1
                    : from;
                return Transform.scale(
                  scale: start + (1 - start) * way.value,
                  alignment: alignment.resolve(part.direction),
                  child: child,
                );
              },
            ),
    );
  }
}

/// The edge of a menu or a popover that stands at what opened it.
AlignmentGeometry nothingOpensFrom(RawPopoverInfo info) =>
    info.side == RawPopoverSide.above
    ? Alignment.bottomCenter
    : Alignment.topCenter;
