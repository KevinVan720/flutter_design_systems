// A gap cut, never painted (Frosted's law: nothing pretends to be the
// ground). Plumbing of the components.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'plain_web.dart';

/// Clips its child clear of a hole, so what lies under the child (its glass,
/// the backdrop) shows through the gap. [hole] gives the hole's outline,
/// already grown by the gap, in the child's coordinates for the child's size;
/// [signature] holds whatever the outline depends on besides the size, so
/// the clip is redrawn only when it changes.
///
/// The outline is cut by the even-odd rule (a field round the child and the
/// hole), not `Path.combine`, whose difference the web renderer does not cut
/// in Flutter 3.47. The field reaches [reach] past the child's box, so only
/// the hole is taken: the child's shadow and anything drawn past its box
/// keep their space.
class FrostedCutClipper extends CustomClipper<Path> {
  /// Clips clear of [hole]; [signature] is what the hole depends on.
  const FrostedCutClipper(this.hole, this.signature);

  /// The hole's outline for the child's size.
  final Path Function(Size size) hole;

  /// What [hole] depends on besides the size.
  final Object signature;

  /// How far past the child's box the clip leaves it whole.
  static const double reach = 96;

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect((Offset.zero & size).inflate(reach))
    ..addPath(hole(size), Offset.zero);

  // What the semantics tree clips its nodes to: by default the child's own
  // box, which would shrink a target's node to its face.
  @override
  Rect getApproximateClipRect(Size size) => (Offset.zero & size).inflate(reach);

  @override
  bool shouldReclip(FrostedCutClipper oldClipper) =>
      oldClipper.signature != signature;
}

/// [child] with a hole cut clear of what stands on it: clipped round the hole,
/// or, where the engine draws a picture of such a clip in every frame, laid
/// whole and the hole taken out of it.
class FrostedCut extends StatelessWidget {
  /// Cuts [clipper]'s hole out of [child].
  const FrostedCut({required this.clipper, required this.child, super.key});

  /// The hole.
  final FrostedCutClipper clipper;

  /// What it is cut out of.
  final Widget child;

  @override
  Widget build(BuildContext context) => frostedWithoutWasm
      ? _TakenOut(clipper: clipper, child: child)
      : ClipPath(clipper: clipper, child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<FrostedCutClipper>('clipper', clipper));
  }
}

class _TakenOut extends SingleChildRenderObjectWidget {
  const _TakenOut({required this.clipper, required super.child});

  final FrostedCutClipper clipper;

  @override
  _RenderTakenOut createRenderObject(BuildContext context) =>
      _RenderTakenOut(clipper);

  @override
  void updateRenderObject(BuildContext context, _RenderTakenOut box) =>
      box.clipper = clipper;
}

class _RenderTakenOut extends RenderProxyBox {
  _RenderTakenOut(this._clipper);

  FrostedCutClipper _clipper;
  set clipper(FrostedCutClipper v) {
    final again = v.shouldReclip(_clipper);
    _clipper = v;
    if (again) markNeedsPaint();
  }

  // Changes no colour: what is in it is drawn by itself, and laid down after.
  static const _same = ColorFilter.matrix([
    ...[1, 0, 0, 0, 0],
    ...[0, 1, 0, 0, 0],
    ...[0, 0, 1, 0, 0],
    ...[0, 0, 0, 1, 0],
  ]);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !_clipper.hole(size).contains(position) &&
      super.hitTest(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    void cut(PaintingContext context, Offset offset) {
      super.paint(context, offset);
      context.canvas.drawPath(
        _clipper.hole(size).shift(offset),
        Paint()..blendMode = BlendMode.dstOut,
      );
    }

    if (needsCompositing) {
      layer = context.pushLayer(
        (layer as ColorFilterLayer?) ?? ColorFilterLayer(colorFilter: _same),
        cut,
        offset,
      ) as ColorFilterLayer?;
      return;
    }
    layer = null;
    context.canvas.saveLayer(
      (offset & size).inflate(FrostedCutClipper.reach),
      Paint(),
    );
    cut(context, offset);
    context.canvas.restore();
  }
}
