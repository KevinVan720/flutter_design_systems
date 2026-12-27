/// What stays in view inside something wider that scrolls sideways.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays [child] out [width] wide in the wider content of the nearest
/// [Scrollable] that goes sideways, and keeps it in view as that scrolls. It is
/// as wide as its place, and asks for no width itself.
class InView extends StatelessWidget {
  /// Keeps [child], [width] wide, in view.
  const InView({super.key, required this.width, required this.child});

  /// How wide the place is that is scrolled in.
  final double width;

  /// What stays in view.
  final Widget child;

  @override
  Widget build(BuildContext context) => _InView(
    width: width,
    position: Scrollable.maybeOf(context, axis: Axis.horizontal)?.position,
    direction: Directionality.of(context),
    child: child,
  );
}

class _InView extends SingleChildRenderObjectWidget {
  const _InView({
    required this.width,
    required this.position,
    required this.direction,
    required Widget super.child,
  });

  final double width;
  final ScrollPosition? position;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderInView(width, position, direction);

  @override
  void updateRenderObject(BuildContext context, _RenderInView renderObject) {
    renderObject
      ..width = width
      ..position = position
      ..direction = direction;
  }
}

class _RenderInView extends RenderShiftedBox {
  _RenderInView(this._width, this._position, this._direction) : super(null);

  double _width;
  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  ScrollPosition? _position;
  set position(ScrollPosition? value) {
    if (value == _position) return;
    if (attached) _position?.removeListener(_moved);
    _position = value;
    if (attached) _position?.addListener(_moved);
    _moved();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    _moved();
  }

  void _moved() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position?.addListener(_moved);
  }

  @override
  void detach() {
    _position?.removeListener(_moved);
    super.detach();
  }

  // Asked for as late as it is drawn: a scroll position may still be put right
  // after what it scrolls has been laid out.
  void _place() {
    final child = this.child;
    if (child == null) return;
    final spare = size.width - child.size.width;
    final position = _position;
    final scrolled = position != null && position.hasPixels
        ? position.pixels.clamp(0.0, spare)
        : 0.0;
    final fromRight = position != null
        ? position.axisDirection == AxisDirection.left
        : _direction == TextDirection.rtl;
    (child.parentData! as BoxParentData).offset = Offset(
      fromRight ? spare - scrolled : scrolled,
      0,
    );
  }

  BoxConstraints _inner(BoxConstraints constraints) =>
      BoxConstraints.tightFor(width: math.min(_width, constraints.maxWidth));

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      child?.getMinIntrinsicHeight(_width) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child?.getMaxIntrinsicHeight(_width) ?? 0;

  Size _outer(BoxConstraints constraints, Size inner) => constraints.constrain(
    Size(
      constraints.hasBoundedWidth ? constraints.maxWidth : inner.width,
      inner.height,
    ),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) => _outer(
    constraints,
    child?.getDryLayout(_inner(constraints)) ?? Size.zero,
  );

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = _outer(constraints, Size.zero);
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    size = _outer(constraints, child.size);
    _place();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _place();
    super.paint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    _place();
    return super.hitTestChildren(result, position: position);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    _place();
    super.applyPaintTransform(child, transform);
  }
}
