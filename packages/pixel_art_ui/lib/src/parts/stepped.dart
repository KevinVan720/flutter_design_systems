// Pieces that come and go by whole pixels: unrolled row by row, or moved on in their place.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../grid/device_box.dart';

/// [piece] set in device pixels where it is words alone, as every Pixel part sets its own.
Widget pixelPiece(Widget piece) =>
    piece is Text || piece is RichText ? PixelDeviceBox(child: piece) : piece;

/// How a piece moves by whole pixels.
enum Stepping {
  /// Row by row from its top, over the piece before it.
  unroll,

  /// Past its own box, as a score's digits.
  roll,
}

/// Brings [child] in by whole pixels as [presence] runs from 0 to 1 and takes it out as it runs back. The tree is
/// the same while it runs and after, so [child] keeps its state.
class Stepped extends SingleChildRenderObjectWidget {
  /// [child] as far as it is there.
  const Stepped({
    super.key,
    required this.presence,
    required this.way,
    required this.unit,
    this.goes = false,
    this.up = true,
    required Widget super.child,
  });

  /// How far the piece is there, 0 to 1.
  final Animation<double> presence;

  /// How it moves.
  final Stepping way;

  /// An art pixel here.
  final double unit;

  /// Whether it is the piece on its way out: it keeps the rows the new one has not reached.
  final bool goes;

  /// Whether a rolling piece moves up.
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
