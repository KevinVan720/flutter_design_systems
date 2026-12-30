import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart' show RawPaintsNothing;
import 'internal/steady_round.dart';

/// A [ClipRRect] for what a page scrolls or moves.
///
/// Flutter's web engine works the corners of a clip out from where they come to lie,
/// and cuts by a circle at some places and by an oval at most others. For each it has
/// a program of its own, once more for every kind of drawing in the clip, and the page
/// stands still while a browser compiles it: in the first scroll of a visit, say. In
/// this one it always cuts the same way. Everywhere else it is a [ClipRRect].
///
/// ```dart
/// RawClipRRect(
///   borderRadius: const BorderRadius.all(Radius.circular(22)),
///   child: photo,
/// )
/// ```
///
/// {@category Shapes & painting}
class RawClipRRect extends ClipRRect {
  /// Clips [child] to corners of [borderRadius].
  const RawClipRRect({
    super.key,
    super.borderRadius,
    super.clipBehavior,
    super.child,
  });

  /// The outline [box] is cut to, for a painter that clips by itself with
  /// [Canvas.clipRRect].
  static RRect outlineOf(RRect box) => steadyRound(box);

  @override
  RenderClipRRect createRenderObject(BuildContext context) => _RenderClip(
    borderRadius: borderRadius,
    clipBehavior: clipBehavior,
    textDirection: Directionality.maybeOf(context),
  );
}

class _RenderClip extends RenderClipRRect implements RawPaintsNothing {
  _RenderClip({super.borderRadius, super.clipBehavior, super.textDirection});

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null || clipBehavior == Clip.none) {
      return super.paint(context, offset);
    }
    final box = Offset.zero & size;
    layer = context.pushClipRRect(
      needsCompositing,
      offset,
      box,
      steadyRound(borderRadius.resolve(textDirection).toRRect(box)),
      (context, offset) => context.paintChild(child, offset),
      clipBehavior: clipBehavior,
      oldLayer: layer as ClipRRectLayer?,
    );
  }
}
