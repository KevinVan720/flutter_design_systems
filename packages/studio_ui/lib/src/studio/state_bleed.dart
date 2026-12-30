import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Draws [child] wider than its place by [by] on both sides, so that the
/// surface behind a pressed row reaches past its content while the content
/// stays in line with the rest. A press out there counts too.
class StateBleed extends SingleChildRenderObjectWidget {
  /// [child], wider by [by] on both sides.
  const StateBleed({super.key, required this.by, super.child})
    : assert(by >= 0);

  /// How far it reaches out on both sides.
  final double by;

  @override
  RenderStateBleed createRenderObject(BuildContext context) =>
      RenderStateBleed(by);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderStateBleed renderObject,
  ) => renderObject.by = by;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('by', by));
  }
}

/// The render object of [StateBleed].
class RenderStateBleed extends RenderProxyBox {
  /// A render object whose child reaches out by [by] on both sides.
  RenderStateBleed(this._by);

  double _by;

  /// How far the child reaches out on both sides.
  double get by => _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  BoxConstraints _wider(BoxConstraints c) => c.hasBoundedWidth
      ? BoxConstraints(
          minWidth: c.minWidth + 2 * by,
          maxWidth: c.maxWidth + 2 * by,
          minHeight: c.minHeight,
          maxHeight: c.maxHeight,
        )
      : c;

  Size _own(BoxConstraints c, Size child) =>
      c.constrain(Size(math.max(0, child.width - 2 * by), child.height));

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, super.computeMinIntrinsicWidth(height) - 2 * by);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, super.computeMaxIntrinsicWidth(height) - 2 * by);

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width + 2 * by);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width + 2 * by);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return _own(constraints, child.getDryLayout(_wider(constraints)));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child?.getDryBaseline(_wider(constraints), baseline);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_wider(constraints), parentUsesSize: true);
    size = _own(constraints, child.size);
  }

  Offset get _shift => Offset(-by, 0);

  @override
  Rect get paintBounds =>
      Rect.fromLTWH(-by, 0, size.width + 2 * by, size.height);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) context.paintChild(child, offset + _shift);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!paintBounds.contains(position)) return false;
    if (hitTestChildren(result, position: position) || hitTestSelf(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: _shift,
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(-by, 0, 0, 1);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('by', by));
  }
}
