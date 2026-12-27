import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [child] in a place narrower than it by [start] and [end]: a ground under
/// words that stand where they would without it, a line over the next one's.
/// Not exported.
class AntOutset extends SingleChildRenderObjectWidget {
  /// Narrows the place of [child].
  const AntOutset({super.key, this.start = 0, this.end = 0, super.child});

  /// How far it stands out before its place.
  final double start;

  /// How far it stands out after it.
  final double end;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOutset(start, end, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderOutset).aim(
        start,
        end,
        Directionality.of(context),
      );
}

class _RenderOutset extends RenderShiftedBox {
  _RenderOutset(this._start, this._end, this._direction) : super(null);

  double _start, _end;
  TextDirection _direction;

  void aim(double start, double end, TextDirection direction) {
    if (start == _start && end == _end && direction == _direction) return;
    _start = start;
    _end = end;
    _direction = direction;
    markNeedsLayout();
  }

  double get _both => _start + _end;

  BoxConstraints _inside(BoxConstraints room) => room.copyWith(
    minWidth: room.minWidth == 0 ? 0 : room.minWidth + _both,
    maxWidth: room.maxWidth + _both,
  );

  Size _outside(BoxConstraints room, Size size) =>
      room.constrain(Size(size.width - _both, size.height));

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, super.computeMinIntrinsicWidth(height) - _both);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, super.computeMaxIntrinsicWidth(height) - _both);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _outside(
    constraints,
    child?.getDryLayout(_inside(constraints)) ?? Size.zero,
  );

  @override
  void performLayout() {
    final piece = child!..layout(_inside(constraints), parentUsesSize: true);
    size = _outside(constraints, piece.size);
    final before = _direction == TextDirection.ltr ? _start : _end;
    (piece.parentData! as BoxParentData).offset = Offset(-before, 0);
  }

  // What stands out can be pressed too.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      hitTestChildren(result, position: position);
}
