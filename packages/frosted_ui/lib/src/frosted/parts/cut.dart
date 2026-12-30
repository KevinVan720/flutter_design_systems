// A gap cut, never painted (Frosted's law: nothing pretends to be the
// ground). Plumbing of the components.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'plain_web.dart';

/// Cuts a [hole] out of its child, so that what is behind it shows.
///
/// It is drawn again only when the size or [signature] changes. The space round
/// the child, up to [reach], isn't cut off, so that shadows stay.
class FrostedCutClipper extends CustomClipper<Path> {
  /// Cuts out [hole], which depends on [signature].
  const FrostedCutClipper(this.hole, this.signature);

  /// The shape of the hole for the size of the child.
  final Path Function(Size size) hole;

  /// What the hole depends on other than the size.
  final Object signature;

  /// How far outside the child nothing is cut off.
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

/// A [child] with a hole. In a web build without WebAssembly the hole is erased
/// instead of clipped, because the clip would be slow there.
class FrostedCut extends StatelessWidget {
  /// Cuts the hole of [clipper] out of [child].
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
