import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Centres [child] on whole pixels, so that its thin lines stay sharp.
class LedgerPixelCenter extends SingleChildRenderObjectWidget {
  /// Centres [child].
  const LedgerPixelCenter({super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPixelCenter(MediaQuery.devicePixelRatioOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderPixelCenter).ratio = MediaQuery.devicePixelRatioOf(
      context,
    );
  }
}

class _RenderPixelCenter extends RenderPositionedBox {
  _RenderPixelCenter(this._ratio);

  double _ratio;
  set ratio(double value) {
    if (value == _ratio) return;
    _ratio = value;
    markNeedsLayout();
  }

  @override
  void alignChild() {
    super.alignChild();
    final data = child!.parentData! as BoxParentData;
    double snap(double v) => (v * _ratio).roundToDouble() / _ratio;
    data.offset = Offset(snap(data.offset.dx), snap(data.offset.dy));
  }
}
