// Pieces that come and go on a roller: a sign's blind, a counter's drum, a shutter, a key out of its slot.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// How something rolls into place.
enum Rolling {
  /// Straight past the edge, as the blind of a sign.
  blind,

  /// Round a wheel, whose edges are farther away.
  drum,

  /// Shown from its top down.
  open,

  /// Up out of a recess.
  key,
}

/// Rolls [child] in as [presence] goes from 0 to 1, and out as it goes back. [child] keeps its state all the time.
class Rolled extends SingleChildRenderObjectWidget {
  /// [child], as far as [presence] shows it.
  const Rolled({
    super.key,
    required this.presence,
    required this.way,
    this.from = 1,
    required Widget super.child,
  });

  /// How much of it shows, from 0 to 1.
  final Animation<double> presence;

  /// How it rolls.
  final Rolling way;

  /// The side it comes from: 1 from below, -1 from above.
  final double from;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRolled(presence, way, from);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderRolled)
        ..presence = presence
        ..way = way
        ..from = from;
}

class _RenderRolled extends RenderProxyBox {
  _RenderRolled(this._presence, this._way, this._from);

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (identical(value, _presence)) return;
    if (attached) _presence.removeListener(_moved);
    _presence = value;
    if (attached) _presence.addListener(_moved);
    _moved();
  }

  Rolling _way;
  set way(Rolling value) {
    if (value == _way) return;
    _way = value;
    _moved();
  }

  double _from;
  set from(double value) {
    if (value == _from) return;
    _from = value;
    markNeedsPaint();
  }

  // The side this run began on: a piece that turns back half way goes out where it came in.
  double? _side;

  // A fade is a layer of its own: what cuts the piece off further up has to
  // cut a layer then, not a drawing.
  bool _fades = false;

  @override
  bool get alwaysNeedsCompositing => child != null && _fades;

  void _moved() {
    final t = _presence.value;
    final fades = _way == Rolling.key && t > 0 && t < 1;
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
    final t = _presence.value.clamp(0.0, 1.0);
    if (t == 0 || t == 1) {
      layer = null;
      _side = null;
      if (t == 1) super.paint(context, offset);
      return;
    }
    final away = (1 - t) * (_side ??= _from);
    final old = layer;
    switch (_way) {
      case Rolling.blind:
        layer = context.pushClipRect(
          needsCompositing,
          offset,
          Offset.zero & size,
          (context, offset) =>
              super.paint(context, offset + Offset(0, away * size.height)),
          oldLayer: old is ClipRectLayer ? old : null,
        );
      case Rolling.open:
        // What stands out of the row at its sides, a shadow, is not cut.
        layer = context.pushClipRect(
          needsCompositing,
          offset,
          Rect.fromLTRB(-12, -12, size.width + 12, size.height * t),
          super.paint,
          oldLayer: old is ClipRectLayer ? old : null,
        );
      case Rolling.drum:
        final turn = away * math.pi / 2;
        layer = context.pushTransform(
          needsCompositing,
          offset,
          Matrix4.translationValues(
              0,
              size.height * (.5 + math.sin(turn) * 2 / math.pi),
              0,
            )
            ..scaleByDouble(1, math.cos(turn), 1, 1)
            ..translateByDouble(0, -size.height / 2, 0, 1),
          super.paint,
          oldLayer: old is TransformLayer ? old : null,
        );
      case Rolling.key:
        layer = context.pushOpacity(
          offset,
          (Curves.easeOut.transform(t) * 255).round(),
          (context, offset) =>
              super.paint(context, offset + Offset(0, away * 14)),
          oldLayer: old is OpacityLayer ? old : null,
        );
    }
  }
}
