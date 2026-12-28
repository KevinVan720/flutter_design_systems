import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A sign to press at the end of a line: the way to a talk, a row's menu.
///
/// The sign itself ends where the line does, on the edge on which everything
/// else ends. The key round it is wider, for a finger, and has a ground under a
/// pointer; that runs past the edge. A [StintEdgeSigns] round the page lets it
/// be pressed there too.
class StintEdgeSign extends SingleChildRenderObjectWidget {
  /// Creates a [StintEdgeSign].
  const StintEdgeSign({
    super.key,
    required this.sign,
    this.atStart = false,
    required super.child,
  });

  /// How wide the sign is drawn, in the middle of the key [child].
  final double sign;

  /// Whether it begins its line instead.
  final bool atStart;

  bool _toRight(BuildContext context) =>
      (Directionality.of(context) == TextDirection.ltr) != atStart;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEdgeSign(sign, _toRight(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEdgeSign)
        ..sign = sign
        ..toRight = _toRight(context);
}

class _RenderEdgeSign extends RenderProxyBox {
  _RenderEdgeSign(this._sign, this._toRight);

  double _sign;
  set sign(double value) {
    if (value == _sign) return;
    _sign = value;
    _moved();
  }

  bool _toRight;
  set toRight(bool value) {
    if (value == _toRight) return;
    _toRight = value;
    _moved();
  }

  void _moved() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  _RenderEdgeSigns? _page;

  // Whether the last hit test came to it. A row keeps what is round a key of its
  // own out of the result.
  bool _reached = false;

  Offset get _by {
    final by = math.max(0.0, (size.width - _sign) / 2);
    return Offset(_toRight ? by : -by, 0);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! _RenderEdgeSigns) {
      above = above.parent;
    }
    _page = (above as _RenderEdgeSigns?)?.._signs.add(this);
  }

  @override
  void detach() {
    _page?._signs.remove(this);
    _page = null;
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child case final child?) context.paintChild(child, offset + _by);
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.translateByDouble(_by.dx, 0, 0, 1);

  // The room in the line stays the key's, though it is drawn further out.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    _reached = true;
    final on = position - _by;
    if (child.size.contains(on)) {
      return result.addWithPaintOffset(
        offset: _by,
        position: position,
        hitTest: (result, on) => child.hitTest(result, position: on),
      );
    }
    final middle = child.size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(middle),
      position: middle,
      hitTest: (result, _) => child.hitTest(result, position: middle),
    );
  }
}

/// Lets each [StintEdgeSign] on a page be pressed as far as it is drawn, past
/// the edge of what it stands in.
class StintEdgeSigns extends SingleChildRenderObjectWidget {
  /// Creates a [StintEdgeSigns].
  const StintEdgeSigns({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEdgeSigns();
}

class _RenderEdgeSigns extends RenderProxyBox {
  final Set<_RenderEdgeSign> _signs = {};

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final sign in _signs) {
      if (!sign.hasSize) continue;
      final room = MatrixUtils.transformRect(
        sign.getTransformTo(this),
        Offset.zero & sign.size,
      );
      if (room.contains(position) || !room.shift(sign._by).contains(position)) {
        continue;
      }
      // Beside its room: as if on its edge, unless something covers it there.
      final edge = Offset(
        sign._by.dx > 0 ? room.right - .1 : room.left + .1,
        position.dy,
      );
      sign._reached = false;
      super.hitTestChildren(BoxHitTestResult(), position: edge);
      if (!sign._reached) continue;
      return result.addWithPaintOffset(
        offset: position - edge,
        position: position,
        hitTest: (result, edge) =>
            super.hitTestChildren(result, position: edge),
      );
    }
    return super.hitTestChildren(result, position: position);
  }
}
