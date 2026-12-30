// Pieces that come and go by whole pixels: unrolled row by row, or moved on in their place.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../grid/device_box.dart';

/// Shows [piece] as Pixel's components show their content: a [Text] or a
/// [RichText] in a [PixelDeviceBox], anything else as it is.
Widget pixelPiece(Widget piece) =>
    piece is Text || piece is RichText ? PixelDeviceBox(child: piece) : piece;

/// How new content comes in, by whole pixels.
enum Stepping {
  /// Row by row from the top, over the old content.
  unroll,

  /// Past the edge of its box, as the digits of a counter.
  roll,
}

/// Animates [child] by whole pixels: in while [presence] goes from 0 to 1, and
/// out while it goes back.
class Stepped extends SingleChildRenderObjectWidget {
  /// [child], as far as [presence] shows it.
  const Stepped({
    super.key,
    required this.presence,
    required this.way,
    required this.unit,
    this.goes = false,
    this.up = true,
    required Widget super.child,
  });

  /// How much of it shows, from 0 to 1.
  final Animation<double> presence;

  /// How it moves.
  final Stepping way;

  /// The size of an art pixel.
  final double unit;

  /// Whether it is the old content, which goes away.
  final bool goes;

  /// Whether it moves up, with [Stepping.roll].
  final bool up;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStepped(presence, way, unit, goes, up);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderStepped)
        ..presence = presence
        ..way = way
        ..unit = unit
        ..goes = goes
        ..up = up;
}

class _RenderStepped extends RenderProxyBox {
  _RenderStepped(this._presence, this._way, this._unit, this._goes, this._up);

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (identical(value, _presence)) return;
    if (attached) _presence.removeListener(markNeedsPaint);
    _presence = value;
    if (attached) _presence.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  Stepping _way;
  set way(Stepping value) {
    if (value == _way) return;
    _way = value;
    markNeedsPaint();
  }

  double _unit;
  set unit(double value) {
    if (value == _unit) return;
    _unit = value;
    markNeedsPaint();
  }

  bool _goes;
  set goes(bool value) {
    if (value == _goes) return;
    _goes = value;
    markNeedsPaint();
  }

  bool _up;
  set up(bool value) {
    if (value == _up) return;
    _up = value;
    markNeedsPaint();
  }

  // How this run began: a piece that turns back half way goes out where it came in.
  (bool, bool)? _began;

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
    final t = _presence.value.clamp(0.0, 1.0);
    if (t == 0 || t == 1) {
      layer = null;
      _began = null;
      if (t == 1) super.paint(context, offset);
      return;
    }
    final (goes, up) = _began ??= (_goes, _up);
    double whole(double extent) => (extent / _unit).round() * _unit;
    final old = layer;
    final wide = 2 * _unit;
    final (box, shift) = switch (_way) {
      Stepping.unroll when goes => (
        Rect.fromLTRB(
          -wide,
          whole(size.height * (1 - t)),
          size.width + wide,
          size.height + wide,
        ),
        0.0,
      ),
      Stepping.unroll => (
        Rect.fromLTRB(-wide, -wide, size.width + wide, whole(size.height * t)),
        0.0,
      ),
      Stepping.roll => (
        Offset.zero & size,
        whole(size.height * (1 - t)) * (goes == up ? -1 : 1),
      ),
    };
    layer = context.pushClipRect(
      needsCompositing,
      offset,
      box,
      (context, offset) => super.paint(context, offset + Offset(0, shift)),
      oldLayer: old is ClipRectLayer ? old : null,
    );
  }
}
