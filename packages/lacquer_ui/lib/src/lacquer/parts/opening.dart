// A piece that opens from its middle as a folding screen does, and closes to it.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Opens [child] from its middle as [presence] runs from 0 to 1, and closes it as it runs back. The tree is the same
/// while it runs and after, so [child] keeps its state.
class LacquerOpening extends SingleChildRenderObjectWidget {
  /// [child] as far as it is there.
  const LacquerOpening({
    super.key,
    required this.presence,
    this.from = 0,
    this.axis = Axis.horizontal,
    required Widget super.child,
  });

  /// How far the piece is there, 0 to 1.
  final Animation<double> presence;

  /// The share of the run that passes before it begins to open: half of it where another piece closes first.
  final double from;

  /// Which way it opens.
  final Axis axis;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLacquerOpening(presence, from, axis);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderLacquerOpening)
        ..presence = presence
        ..from = from
        ..axis = axis;
}

class _RenderLacquerOpening extends RenderProxyBox {
  _RenderLacquerOpening(this._presence, this._from, this._axis);

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (identical(value, _presence)) return;
    if (attached) _presence.removeListener(markNeedsPaint);
    _presence = value;
    if (attached) _presence.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  double _from;
  set from(double value) {
    if (value == _from) return;
    _from = value;
    markNeedsPaint();
  }

  Axis _axis;
  set axis(Axis value) {
    if (value == _axis) return;
    _axis = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _presence.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _presence.removeListener(markNeedsPaint);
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
    // A letter may run a little past its box.
    const past = 8.0;
    final open = _axis == Axis.horizontal
        ? Size((size.width + 2 * past) * t, size.height + 2 * past)
        : Size(size.width + 2 * past, (size.height + 2 * past) * t);
    layer = context.pushClipRect(
      needsCompositing,
      offset,
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: open.width,
        height: open.height,
      ),
      super.paint,
      oldLayer: layer as ClipRectLayer?,
    );
  }
}
