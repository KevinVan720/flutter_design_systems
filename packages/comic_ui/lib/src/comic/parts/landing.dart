// How a thing comes onto the page: cut in a little too large, it settles as a stamp does, and goes in a cut.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// How large something of [size] stands when it has landed as far as [there]: too large by a sixth at first, and by no
/// more than a few pixels when it is wide.
double comicLandingScale(double there, Size size) =>
    1 + (1 - there) * math.min(.3, 12 / math.max(1, size.longestSide));

/// [child] on its way down onto the page, as far as [presence]; with [cutAway] it is gone at once.
class ComicLanding extends SingleChildRenderObjectWidget {
  /// Creates a [ComicLanding].
  const ComicLanding({
    super.key,
    required this.presence,
    required this.curve,
    this.cutAway = false,
    this.from = 0,
    required Widget super.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// How it settles: past its size and back, as something that hits the page does.
  final Curve curve;

  /// Whether it is the one that goes.
  final bool cutAway;

  /// How far below its place it comes from, in its own heights.
  final double from;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLanding(presence, curve, cutAway, from);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderLanding)
        ..presence = presence
        ..curve = curve
        ..cutAway = cutAway
        ..from = from;
}

class _RenderLanding extends RenderProxyBox {
  _RenderLanding(this._presence, this._curve, this._cutAway, this._from);

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (value == _presence) return;
    if (attached) {
      _presence.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _presence = value;
    markNeedsPaint();
  }

  Curve _curve;
  set curve(Curve value) {
    if (value == _curve) return;
    _curve = value;
    markNeedsPaint();
  }

  bool _cutAway;
  set cutAway(bool value) {
    if (value == _cutAway) return;
    _cutAway = value;
    markNeedsPaint();
  }

  double _from;
  set from(double value) {
    if (value == _from) return;
    _from = value;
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

  Matrix4? get _shift {
    final presence = _presence.value.clamp(0.0, 1.0);
    if (presence >= 1) return null;
    final there = _curve.transform(presence);
    final scale = comicLandingScale(there, size);
    final center = size.center(Offset.zero);
    return Matrix4.identity()
      ..translateByDouble(
        center.dx,
        center.dy + _from * (1 - there) * size.height,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final shift = _shift;
    if (shift != null) transform.multiply(shift);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_cutAway) return;
    final shift = _shift;
    if (shift == null) return super.paint(context, offset);
    context.pushTransform(needsCompositing, offset, shift, super.paint);
  }
}
