/// A fade that is no layer once it has ended. Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [child] at the opacity [opacity] says. Fully there it is painted as if
/// nothing stood round it, where a `FadeTransition` keeps a layer of its own;
/// the taps and a screen reader reach it from the first frame on.
class FadingIn extends SingleChildRenderObjectWidget {
  /// Paints [child] at [opacity].
  const FadingIn({super.key, required this.opacity, super.child});

  /// 0 for nothing, 1 for fully there.
  final ValueListenable<double> opacity;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFadingIn(opacity);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFadingIn).opacity = opacity;
}

class _RenderFadingIn extends RenderProxyBox {
  _RenderFadingIn(this._opacity);

  ValueListenable<double> _opacity;
  set opacity(ValueListenable<double> value) {
    if (value == _opacity) return;
    if (attached) {
      _opacity.removeListener(_changed);
      value.addListener(_changed);
    }
    _opacity = value;
    _changed();
  }

  late int _alpha = _now;
  int get _now => (_opacity.value.clamp(0, 1) * 255).round();

  void _changed() {
    final alpha = _now;
    if (alpha == _alpha) return;
    final layered = alwaysNeedsCompositing;
    _alpha = alpha;
    if (alwaysNeedsCompositing != layered) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _opacity.addListener(_changed);
    _changed();
  }

  @override
  void detach() {
    _opacity.removeListener(_changed);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing =>
      child != null && _alpha > 0 && _alpha < 255;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_alpha == 255) {
      layer = null;
      super.paint(context, offset);
    } else if (_alpha == 0) {
      layer = null;
    } else {
      layer = context.pushOpacity(
        offset,
        _alpha,
        super.paint,
        oldLayer: layer as OpacityLayer?,
      );
    }
  }
}
