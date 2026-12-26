// A piece that comes on and goes out as light does between two filters that turn.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Brings [child] on as [presence] runs from 0 to 1, by the square of the sine of the turn, and takes it out as it
/// runs back. The tree is the same while it runs and after, so [child] keeps its state.
class TurnedLight extends SingleChildRenderObjectWidget {
  /// [child] as far as it is there.
  const TurnedLight({
    super.key,
    required this.presence,
    this.from = 0,
    required Widget super.child,
  });

  /// How far the piece is there, 0 to 1.
  final Animation<double> presence;

  /// The share of the run that passes before it begins: half of it where another piece goes out first.
  final double from;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTurnedLight(presence, from);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTurnedLight)
        ..presence = presence
        ..from = from;
}

class _RenderTurnedLight extends RenderProxyBox {
  _RenderTurnedLight(this._presence, this._from);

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
    final light = math.pow(math.sin(t * math.pi / 2), 2);
    layer = context.pushOpacity(
      offset,
      (light * 255).round(),
      super.paint,
      oldLayer: layer as OpacityLayer?,
    );
  }
}
