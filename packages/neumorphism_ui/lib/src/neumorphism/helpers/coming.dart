// A piece that comes up out of the surface and goes back into it.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Brings [child] up out of the surface as [presence] runs from 0 to 1, and lets it go as it runs back. The tree is the
/// same while it runs and after, so [child] keeps its state.
class NeumorphicComing extends SingleChildRenderObjectWidget {
  /// [child] as far as it is there.
  const NeumorphicComing({
    super.key,
    required this.presence,
    this.from = 0,
    this.scale = 1,
    this.shift = 0,
    required Widget super.child,
  });

  /// How far the piece is there, 0 to 1.
  final Animation<double> presence;

  /// The share of the run that passes before it begins to come: half of it where another piece goes first.
  final double from;

  /// How small it is when it begins.
  final double scale;

  /// How far down it begins, a share of its height.
  final double shift;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNeumorphicComing(presence, from, scale, shift);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderNeumorphicComing)
        ..presence = presence
        ..from = from
        ..scale = scale
        ..shift = shift;
}

class _RenderNeumorphicComing extends RenderProxyBox {
  _RenderNeumorphicComing(this._presence, this._from, this._scale, this._shift);

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (identical(value, _presence)) return;
    if (attached) _presence.removeListener(_moved);
    _presence = value;
    if (attached) _presence.addListener(_moved);
    _moved();
  }

  double _from;
  set from(double value) {
    if (value == _from) return;
    _from = value;
    _moved();
  }

  double _scale;
  set scale(double value) {
    if (value == _scale) return;
    _scale = value;
    markNeedsPaint();
  }

  double _shift;
  set shift(double value) {
    if (value == _shift) return;
    _shift = value;
    markNeedsPaint();
  }

  // A fade is a layer of its own: what cuts the piece off further up has to
  // cut a layer then, not a drawing.
  bool _fades = false;

  @override
  bool get alwaysNeedsCompositing => child != null && _fades;

  void _moved() {
    final t = (_presence.value - _from) / (1 - _from);
    final fades = t > 0 && t < 1;
    if (fades != _fades) {
      _fades = fades;
      markNeedsCompositingBitsUpdate();
    }
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _presence.addListener(_moved);
    _moved();
  }

  @override
  void detach() {
    _presence.removeListener(_moved);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final t = ((_presence.value - _from) / (1 - _from)).clamp(0.0, 1.0);
    if (t == 0 || t == 1) {
      layer = null;
      if (t == 1) super.paint(context, offset);
      return;
    }
    final size = _scale + (1 - _scale) * t;
    final middle = this.size.center(
      Offset(0, this.size.height * _shift * (1 - t)),
    );
    layer = context.pushOpacity(
      offset,
      (t * 255).round(),
      size == 1
          ? (context, offset) => super.paint(
              context,
              offset + Offset(0, this.size.height * _shift * (1 - t)),
            )
          : (context, offset) => context.pushTransform(
              needsCompositing,
              offset,
              Matrix4.translationValues(middle.dx, middle.dy, 0)
                ..scaleByDouble(size, size, 1, 1)
                ..translateByDouble(
                  -this.size.width / 2,
                  -this.size.height / 2,
                  0,
                  1,
                ),
              super.paint,
            ),
      oldLayer: layer as OpacityLayer?,
    );
  }
}
