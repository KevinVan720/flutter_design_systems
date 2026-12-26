// Pieces of light that come and go: line by line in place, or up from their foot.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Projects [child] as [presence] runs from 0 to 1 and takes it back as it runs back. The tree is the same while it
/// runs and after, so [child] keeps its state.
class Projected extends SingleChildRenderObjectWidget {
  /// [child] as far as it is there.
  const Projected({
    super.key,
    required this.presence,
    required this.comes,
    required this.pitch,
    this.foot,
    this.from = 0,
    required Widget super.child,
  });

  /// How far the piece is there, 0 to 1.
  final Animation<double> presence;

  /// Whether it is the piece that comes: its lines grow from their feet, a leaving piece's stay at their heads, so that the two never lie on each other.
  final bool comes;

  /// From line to line; 0: it fades.
  final double pitch;

  /// The light of the edge it rises with; null: it comes in place.
  final Color? foot;

  /// The share of the run that passes before it begins.
  final double from;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderProjected(presence, comes, pitch, foot, from);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderProjected)
        ..presence = presence
        ..comes = comes
        ..pitch = pitch
        ..foot = foot
        ..from = from;
}

class _RenderProjected extends RenderProxyBox {
  _RenderProjected(
    this._presence,
    this._comes,
    this._pitch,
    this._foot,
    this._from,
  );

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (identical(value, _presence)) return;
    if (attached) _presence.removeListener(_moved);
    _presence = value;
    if (attached) _presence.addListener(_moved);
    _moved();
  }

  bool _comes;
  set comes(bool value) {
    if (value == _comes) return;
    _comes = value;
    markNeedsPaint();
  }

  double _pitch;
  set pitch(double value) {
    if (value == _pitch) return;
    _pitch = value;
    _moved();
  }

  Color? _foot;
  set foot(Color? value) {
    if (value == _foot) return;
    _foot = value;
    _moved();
  }

  double _from;
  set from(double value) {
    if (value == _from) return;
    _from = value;
    _moved();
  }

  // How this run began: a piece that turns back half way keeps to its own lines.
  bool? _began;

  // A fade is a layer of its own: what cuts the piece off further up has to
  // cut a layer then, not a drawing.
  bool _fades = false;

  @override
  bool get alwaysNeedsCompositing => child != null && _fades;

  void _moved() {
    final t = (_presence.value - _from) / (1 - _from);
    final fades = t > 0 && t < 1 && _foot == null && _pitch <= 0;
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
      _began = null;
      if (t == 1) super.paint(context, offset);
      return;
    }
    final old = layer;
    final light = _foot;
    if (light != null) {
      final top = size.height * (1 - t);
      layer = context.pushClipRect(
        needsCompositing,
        offset,
        Rect.fromLTRB(-12, top, size.width + 12, size.height + 12),
        super.paint,
        oldLayer: old is ClipRectLayer ? old : null,
      );
      context.canvas.drawRect(
        Rect.fromLTWH(offset.dx, offset.dy + top - .75, size.width, 1.5),
        Paint()..color = light.withValues(alpha: light.a * (1 - t * t)),
      );
      return;
    }
    if (_pitch <= 0) {
      layer = context.pushOpacity(
        offset,
        (t * 255).round(),
        super.paint,
        oldLayer: old is OpacityLayer ? old : null,
      );
      return;
    }
    final comes = _began ??= _comes;
    final lines = Path();
    for (var y = -2 * _pitch; y < size.height + 2 * _pitch; y += _pitch) {
      lines.addRect(
        Rect.fromLTWH(
          -8,
          comes ? y + _pitch * (1 - t) : y,
          size.width + 16,
          _pitch * t,
        ),
      );
    }
    layer = context.pushClipPath(
      needsCompositing,
      offset,
      lines.getBounds(),
      lines,
      super.paint,
      oldLayer: old is ClipPathLayer ? old : null,
    );
  }
}
