import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

/// Keeps a small control at its own size, as a switch in a column that
/// stretches its children: at the start and in the middle of the row.
///
/// With [maxWidth] a wide button is at most that wide, at [along] in its space.
/// For Frosted's own components.
class FrostedOwnSize extends SingleChildRenderObjectWidget {
  /// Keeps the size of its child.
  const FrostedOwnSize({
    required super.child,
    this.maxWidth = double.infinity,
    this.along = -1,
    super.key,
  });

  /// The greatest width.
  final double maxWidth;

  /// Where it is in its space: -1 is the start, 0 the middle and 1 the end.
  final double along;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOwnSize(
    Directionality.maybeOf(context) ?? TextDirection.ltr,
    maxWidth,
    along,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderOwnSize)
      ..direction = Directionality.maybeOf(context) ?? TextDirection.ltr
      ..maxWidth = maxWidth
      ..along = along;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('maxWidth', maxWidth))
      ..add(DoubleProperty('along', along));
  }
}

class _RenderOwnSize extends RenderShiftedBox implements RawPaintsNothing {
  _RenderOwnSize(this._direction, this._maxWidth, this._along) : super(null);

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  double _maxWidth;
  set maxWidth(double value) {
    if (value == _maxWidth) return;
    _maxWidth = value;
    markNeedsLayout();
  }

  double _along;
  set along(double value) {
    if (value == _along) return;
    _along = value;
    markNeedsLayout();
  }

  BoxConstraints _inner(BoxConstraints c) {
    final loose = c.loosen();
    return loose.maxWidth <= _maxWidth
        ? loose
        : loose.copyWith(maxWidth: _maxWidth);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(child.getDryLayout(_inner(constraints)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    final dx = size.width - child.size.width;
    final dy = size.height - child.size.height;
    final start = (1 + _along) / 2;
    (child.parentData! as BoxParentData).offset = Offset(
      dx * (_direction == TextDirection.rtl ? 1 - start : start),
      dy / 2,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // The child's own test decides: its target may reach past this box,
    // but never onto a neighbour in the same run.
    if (!size.contains(position) && _onNeighbour(position)) return false;
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }

  bool _onNeighbour(Offset position) {
    final own = parentData;
    if (own is! ContainerBoxParentData<RenderBox>) return false;
    final at = own.offset + position;
    for (final other in [own.previousSibling, own.nextSibling]) {
      if (other == null || !other.hasSize) continue;
      final data = other.parentData! as BoxParentData;
      if ((data.offset & other.size).contains(at)) return true;
    }
    return false;
  }
}
