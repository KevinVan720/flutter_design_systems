import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import 'common.dart';

// How what stands over a page comes and goes. Not exported.

/// How a menu opens and closes.
const RawMotion nothingOpeningMotion = RawMotion.timed(
  duration: Duration(milliseconds: 220),
  reverseDuration: Duration(milliseconds: 160),
  curve: nothingEase,
  reverseCurve: Curves.linear,
);

/// How a dialog opens and closes.
const RawMotion nothingDialogMotion = RawMotion.timed(
  duration: Duration(milliseconds: 400),
  reverseDuration: Duration(milliseconds: 180),
  curve: nothingEase,
  reverseCurve: Curves.easeIn,
);

/// How a sheet opens and closes.
const RawMotion nothingSheetMotion = RawMotion.timed(
  duration: Duration(milliseconds: 420),
  reverseDuration: Duration(milliseconds: 240),
  curve: nothingEase,
  reverseCurve: Cubic(0.4, 0, 1, 0.8),
);

/// How a toast opens and closes.
const RawMotion nothingNoteMotion = RawMotion.timed(
  duration: Duration(milliseconds: 240),
  reverseDuration: Duration(milliseconds: 160),
  curve: nothingEase,
  reverseCurve: Curves.linear,
);

/// Something above the page that opens with [animation]: it grows or shrinks
/// from the size [from] to its own.
class NothingOpening extends StatelessWidget {
  /// Opens [child] on a surface that looks like [face].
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

  /// The component it belongs to.
  final NothingPart part;

  /// How it looks when it is open.
  final NothingFace face;

  /// How far it is open; null is always open.
  final Animation<double>? animation;

  /// The size it opens from, as a share of its own.
  final double from;

  /// The size it closes to; null keeps its own, so that it only fades.
  final double? fromAtEnd;

  /// The point that stays in its place while the size changes.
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

/// The edge of a menu or a popover that is beside what opened it.
AlignmentGeometry nothingOpensFrom(RawPopoverInfo info) =>
    info.side == RawPopoverSide.above
    ? Alignment.bottomCenter
    : Alignment.topCenter;
