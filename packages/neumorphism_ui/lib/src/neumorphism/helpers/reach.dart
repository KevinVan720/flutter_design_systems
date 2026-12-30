// A face's reach: the platform's least target round a face the density draws shorter, as Material pads its inputs
// (MaterialTapTargetSize.padded). The face keeps the density's height; the box, a press and the spoken node take the
// target's. A control that stands at its target across too is laid out on ui_core's RawTapTargetPadding.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Makes the area that can be pressed at least [height] high, with [child] in its middle. A press above or below the
/// child counts as one on its middle line, and a press at its side as one [inset] inside it. Neumorphism's components
/// do this by themselves.
class NeumorphicReach extends SingleChildRenderObjectWidget {
  /// Around [child].
  const NeumorphicReach({
    super.key,
    required this.height,
    this.inset = 0,
    super.child,
  }) : assert(height >= 0 && inset >= 0);

  /// The smallest height of the area.
  final double height;

  /// How far inside the child a press at its side counts.
  final double inset;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReach(height, inset);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReach)
        ..height = height
        ..inset = inset;
}

class _RenderReach extends RenderShiftedBox {
  _RenderReach(this._height, this.inset) : super(null);

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  double inset;

  @override
  double computeMinIntrinsicWidth(double height) =>
      child?.getMinIntrinsicWidth(height) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      child?.getMaxIntrinsicWidth(height) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(child?.getMinIntrinsicHeight(width) ?? 0, _height);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(child?.getMaxIntrinsicHeight(width) ?? 0, _height);

  // The face takes the width it is given and its own height.
  BoxConstraints _inner(BoxConstraints c) => c.copyWith(minHeight: 0);

  Size _sized(BoxConstraints c, Size face) =>
      c.constrain(Size(face.width, math.max(face.height, _height)));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.constrain(Size(0, _height));
    return _sized(constraints, child.getDryLayout(_inner(constraints)));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final inner = _inner(constraints);
    final at = child.getDryBaseline(inner, baseline);
    if (at == null) return null;
    final face = child.getDryLayout(inner);
    return at + (_sized(constraints, face).height - face.height) / 2;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(0, _height));
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    size = _sized(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - child.size.width) / 2,
      (size.height - child.size.height) / 2,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null || !size.contains(position)) {
      return super.hitTest(result, position: position);
    }
    final at = (child.parentData! as BoxParentData).offset;
    final onFace = (at & child.size).contains(position);
    // A press on something on the face that answers presses is its own.
    if (onFace) {
      final probe = BoxHitTestResult();
      if (super.hitTest(probe, position: position) &&
          probe.path.any((e) => e.target is RenderPointerListener)) {
        return super.hitTest(result, position: position);
      }
    }
    final w = child.size.width;
    final side = math.min(inset, w / 2);
    final point = Offset(
      (position.dx - at.dx).clamp(side, w - side),
      child.size.height / 2,
    );
    final reached = result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(point),
      position: point,
      hitTest: (result, _) => child.hitTest(result, position: point),
    );
    return reached || (onFace && super.hitTest(result, position: position));
  }
}

/// Makes the area that can be pressed at least [height] high, without taking more space in the layout, such as for the
/// remove button in a chip.
class NeumorphicTallTarget extends SingleChildRenderObjectWidget {
  /// An area for [child].
  const NeumorphicTallTarget({super.key, required this.height, super.child});

  /// The smallest height of the area.
  final double height;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTallTarget(height);
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTallTarget).height = height;
}

class _RenderTallTarget extends RenderProxyBox {
  _RenderTallTarget(this._height);
  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsSemanticsUpdate();
  }

  Rect get _reach {
    final over = math.max(0.0, _height - size.height) / 2;
    return Rect.fromLTRB(0, -over, size.width, size.height + over);
  }

  @override
  Rect get semanticBounds => _reach;
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!_reach.contains(position)) return false;
    // A press above or below the part lands on its middle line at the press's own x.
    final inside = (Offset.zero & size).contains(position);
    final point = inside ? position : Offset(position.dx, size.height / 2);
    final child = this.child;
    final hit =
        child != null &&
        (inside
            ? child.hitTest(result, position: point)
            : result.addWithRawTransform(
                transform: MatrixUtils.forceToPoint(point),
                position: point,
                hitTest: (result, _) => child.hitTest(result, position: point),
              ));
    if (hit) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

/// Keeps a control at its own size, at the start of a wider space, and makes it one element for a screen reader.
class NeumorphicOwnRoot extends SingleChildRenderObjectWidget {
  /// Keeps the size of [child].
  const NeumorphicOwnRoot({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOwnRoot(Directionality.maybeOf(context) ?? TextDirection.ltr);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderOwnRoot).direction =
          Directionality.maybeOf(context) ?? TextDirection.ltr;
}

class _RenderOwnRoot extends RenderShiftedBox {
  _RenderOwnRoot(this._direction) : super(null);

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  Offset _at(Size box, Size child) => Offset(
    _direction == TextDirection.rtl ? box.width - child.width : 0,
    (box.height - child.height) / 2,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(child.getDryLayout(constraints.loosen()));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final inner = constraints.loosen();
    final line = child.getDryBaseline(inner, baseline);
    if (line == null) return null;
    final size = child.getDryLayout(inner);
    return line + _at(constraints.constrain(size), size).dy;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    size = constraints.constrain(child.size);
    (child.parentData! as BoxParentData).offset = _at(size, child.size);
  }

  @override
  Rect get semanticBounds {
    final child = this.child;
    if (child == null) return Offset.zero & size;
    return (child.parentData! as BoxParentData).offset & child.size;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }
}

/// Where a small control is in the larger area that can be pressed: at its start by default, so that the control is in
/// line with what is above and below it.
class NeumorphicSurfacePlace extends InheritedWidget {
  /// Puts the controls in [child] at [alignment].
  const NeumorphicSurfacePlace({
    super.key,
    required this.alignment,
    required super.child,
  });

  /// Where a control is in its area.
  final AlignmentDirectional alignment;

  /// The nearest one, or null.
  static AlignmentDirectional? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<NeumorphicSurfacePlace>()
      ?.alignment;

  /// The nearest one, or the start without one.
  static AlignmentDirectional of(BuildContext context) =>
      maybeOf(context) ?? AlignmentDirectional.centerStart;

  @override
  bool updateShouldNotify(NeumorphicSurfacePlace oldWidget) =>
      alignment != oldWidget.alignment;
}

/// Tells the controls in [child] to take only the space of their surface, because the area that can be pressed is added
/// round them, as in a group of chips.
class NeumorphicTargetOutside extends InheritedWidget {
  /// Tells the controls in [child].
  const NeumorphicTargetOutside({super.key, required super.child});

  /// Whether the controls at [context] take only the space of their surface.
  static bool holds(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeumorphicTargetOutside>() !=
      null;

  @override
  bool updateShouldNotify(NeumorphicTargetOutside oldWidget) => false;
}

/// Puts [key], a round button at the end of a row, in line with the end of the row.
Widget neumorphicAtEnd(Widget key) => NeumorphicSurfacePlace(
  alignment: AlignmentDirectional.centerEnd,
  child: key,
);
