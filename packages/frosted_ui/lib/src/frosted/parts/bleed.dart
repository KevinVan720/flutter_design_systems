import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

/// Lets a scroll view be larger than its place by [reach] at the top and bottom
/// and by [across] at the sides, so that it doesn't cut off a shadow or a focus
/// ring. Give the scroll view the same padding, so that its content stays where
/// it was.
///
/// What is outside the place can be pressed only inside a [FrostedBleedArea],
/// which every page of a `FrostedScaffold` has. For Frosted's own components.
class FrostedBleed extends SingleChildRenderObjectWidget {
  /// Makes [child] larger than its place by [reach], or by [across] at the
  /// sides.
  const FrostedBleed({
    required this.reach,
    this.across,
    super.child,
    super.key,
  });

  /// By how much it is larger at the top and bottom, and at the sides without
  /// [across].
  final double reach;

  /// By how much it is larger at the sides; null uses [reach].
  final double? across;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBleed(reach, across ?? reach);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderBleed)
      ..reach = reach
      ..across = across ?? reach;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('reach', reach))
      ..add(DoubleProperty('across', across));
  }
}

class _RenderBleed extends RenderShiftedBox implements RawPaintsNothing {
  _RenderBleed(this._reach, this._across) : super(null);

  double _reach;
  set reach(double value) {
    if (value == _reach) return;
    _reach = value;
    markNeedsLayout();
  }

  double _across;
  set across(double value) {
    if (value == _across) return;
    _across = value;
    markNeedsLayout();
  }

  _RenderBleedRoom? _room;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (var node = parent; node != null; node = node.parent) {
      if (node is _RenderBleedRoom) {
        _room = node.._bleeds.add(this);
        break;
      }
    }
  }

  @override
  void detach() {
    _room?._bleeds.remove(this);
    _room = null;
    super.detach();
  }

  /// The size of the child, larger than this box.
  Rect get _drawn => Rect.fromLTRB(
    -_across,
    -_reach,
    size.width + _across,
    size.height + _reach,
  );

  /// Finds what is at [position] in the child, also outside this box.
  bool _hitTestReach(BoxHitTestResult result, Offset position) {
    final box = child;
    if (box == null || !hasSize || !_drawn.contains(position)) return false;
    return result.addWithPaintOffset(
      offset: (box.parentData! as BoxParentData).offset,
      position: position,
      hitTest: (result, at) => box.hitTest(result, position: at),
    );
  }

  BoxConstraints _grown(BoxConstraints c) => BoxConstraints(
    minWidth: c.minWidth + 2 * _across,
    maxWidth: c.maxWidth + 2 * _across,
    minHeight: c.minHeight + 2 * _reach,
    maxHeight: c.maxHeight + 2 * _reach,
  );

  Size _less(BoxConstraints c, Size grown) => c.constrain(
    Size(
      math.max(0, grown.width - 2 * _across),
      math.max(0, grown.height - 2 * _reach),
    ),
  );

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    0,
    (child?.getMinIntrinsicWidth(height + 2 * _reach) ?? 0) - 2 * _across,
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    0,
    (child?.getMaxIntrinsicWidth(height + 2 * _reach) ?? 0) - 2 * _across,
  );

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    0,
    (child?.getMinIntrinsicHeight(width + 2 * _across) ?? 0) - 2 * _reach,
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    0,
    (child?.getMaxIntrinsicHeight(width + 2 * _across) ?? 0) - 2 * _reach,
  );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final box = child;
    if (box == null) return constraints.smallest;
    return _less(constraints, box.getDryLayout(_grown(constraints)));
  }

  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      size = constraints.smallest;
      return;
    }
    box.layout(_grown(constraints), parentUsesSize: true);
    (box.parentData! as BoxParentData).offset = Offset(-_across, -_reach);
    size = _less(constraints, box.size);
  }
}

/// An area in which a [FrostedBleed] can also be pressed outside its place, as
/// a chip at the edge of the page. For Frosted's own components.
class FrostedBleedArea extends SingleChildRenderObjectWidget {
  /// An area round [child].
  const FrostedBleedArea({required Widget child, super.key})
    : super(child: child);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBleedRoom();
}

class _RenderBleedRoom extends RenderProxyBox implements RawPaintsNothing {
  final Set<_RenderBleed> _bleeds = {};

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTestChildren(result, position: position)) return true;
    for (final bleed in _bleeds) {
      if (!bleed.attached || !bleed.hasSize) continue;
      final toBleed = bleed.getTransformTo(this);
      if (toBleed.invert() == 0) continue;
      final at = MatrixUtils.transformPoint(toBleed, position);
      if ((Offset.zero & bleed.size).contains(at)) continue;
      if (result.addWithRawTransform(
        transform: toBleed,
        position: position,
        hitTest: (result, at) => bleed._hitTestReach(result, at),
      )) {
        return true;
      }
    }
    return false;
  }
}
