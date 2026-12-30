// A child cut to a box drawn by hand inside its own: the edge a quick fill
// leaves, wandering, never past the child's box (so a tint inside a drawn
// frame never runs over the frame's line, and its edge is never ruled).
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../pencil.dart';
import '../theme.dart';

/// Cuts [child] off at an outline that is drawn by hand. A tap outside the
/// outline still reaches [child].
class SketchHandClip extends StatelessWidget {
  /// [child], cut off by hand.
  const SketchHandClip({
    super.key,
    required this.seed,
    this.radii = BorderRadius.zero,
    this.shape,
    this.inset = 0,
    required this.child,
  });

  /// The number that decides how the outline wobbles. Use the same one as for
  /// the frame round it. See [sketchSeed].
  final int seed;

  /// The radius of each corner.
  final BorderRadiusGeometry radii;

  /// Any other outline, in place of the box with [radii].
  final ShapeBorder? shape;

  /// How far the outline is inside the box.
  final double inset;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) => _HandClipPath(
    clipper: _HandClipper(
      seed,
      radii.resolve(Directionality.of(context)),
      shape,
      Directionality.of(context),
      SketchTheme.of(context).effects.line,
      inset,
    ),
    child: child,
  );
}

class _HandClipPath extends SingleChildRenderObjectWidget {
  const _HandClipPath({required this.clipper, super.child});

  final _HandClipper clipper;

  @override
  RenderClipPath createRenderObject(BuildContext context) =>
      _RenderHandClip(clipper: clipper);

  @override
  void updateRenderObject(BuildContext context, RenderClipPath renderObject) {
    renderObject.clipper = clipper;
  }
}

// Cuts what its child paints; a tap anywhere in its box reaches the child.
class _RenderHandClip extends RenderClipPath {
  _RenderHandClip({super.clipper});

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (hitTestChildren(result, position: position) || hitTestSelf(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

class _HandClipper extends CustomClipper<Path> {
  _HandClipper(
    this.seed,
    this.radii,
    this.shape,
    this.direction,
    this.roughness,
    this.inset,
  );

  final int seed;
  final BorderRadius radii;
  final ShapeBorder? shape;
  final TextDirection direction;
  final double roughness;
  final double inset;

  Path _drawn(Rect rect) {
    final wobble =
        math.min(1.2, SketchMetrics.wobbleShare * rect.shortestSide) *
        roughness;
    final edge = Path();
    if (radii == BorderRadius.zero) {
      SketchPencil.box(seed, rect, wobble: wobble, overshoot: 0, fill: edge);
    } else {
      SketchPencil.loop(
        seed,
        radii.toRRect(rect),
        wobble: wobble,
        over: 0,
        fill: edge,
      );
    }
    return edge;
  }

  @override
  Path getClip(Size size) {
    final box = (Offset.zero & size).deflate(inset);
    if (box.isEmpty) return Path();
    if (shape case final shape?) {
      return shape.getOuterPath(box, textDirection: direction);
    }
    if (box.isEmpty || roughness <= 0) {
      return Path()..addRRect(radii.toRRect(box));
    }
    // Drawn a little inside, then in again by whatever still runs past.
    var inward = 0.0;
    var edge = _drawn(box);
    for (var i = 0; i < 3; i++) {
      final b = edge.getBounds();
      final past = [
        box.left - b.left,
        b.right - box.right,
        box.top - b.top,
        b.bottom - box.bottom,
      ].reduce(math.max);
      if (past <= 0.01) break;
      inward += past;
      final rect = box.deflate(inward);
      if (rect.isEmpty) break;
      edge = _drawn(rect);
    }
    return edge;
  }

  @override
  bool shouldReclip(_HandClipper old) =>
      old.seed != seed ||
      old.radii != radii ||
      old.shape != shape ||
      old.direction != direction ||
      old.roughness != roughness ||
      old.inset != inset;
}
