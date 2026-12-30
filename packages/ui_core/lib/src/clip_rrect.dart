import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart' show RawPaintsNothing;
import 'internal/steady_round.dart';

/// A [ClipRRect] that is faster in a browser, for anything that scrolls or moves.
///
/// Flutter's web engine compiles a shader program for each kind of thing it draws in a
/// rounded clip, and a second one where the clip lies between two pixels. The page
/// stops while it compiles. This clip needs only one. On other platforms it is a plain
/// [ClipRRect].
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

  /// The outline to pass to [Canvas.clipRRect] in a painter of your own, for [box].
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
