// The laid-out room a compact face of several targets stands in at a
// finger (a field with its clear glyph, a strip of joined buttons, a row
// of stars): [RawTapTargetPadding] for a part that is more than one control.
// RawTapTargetPadding sends a tap in its room to the child's centre, which is
// right for one control; a band sends it to the nearest point of the face,
// so a tap above a strip's third button presses the third. The room is in
// the layout, so the area a tap reaches is the band's box. Not exported:
// the parts call it, pages never do.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../theme.dart';
import 'controls.dart';

/// Adds space around a small control, up to the least size a target needs. A
/// tap in it counts as one on the control, [inset] inside its nearest edge.
class MinimalTapBand extends SingleChildRenderObjectWidget {
  /// Adds space around the child.
  const MinimalTapBand({
    super.key,
    this.childHeight,
    this.childWidth,
    this.inset = 4,
    required Widget super.child,
  });

  /// The height the space is measured from; the child's own when null.
  final double? childHeight;

  /// The width the space is measured from; null adds none at the sides.
  final double? childWidth;

  /// How far inside the nearest edge a tap in the space counts.
  final double inset;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTapBand(
    minimalTapTargetHeight(context),
    childHeight,
    childWidth,
    inset,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTapBand)
      ..floor = minimalTapTargetHeight(context)
      ..face = childHeight
      ..across = childWidth
      ..inset = inset;
  }
}

/// The render object of a [MinimalTapBand].
class _RenderTapBand extends RenderShiftedBox {
  /// Adds space up to a least size.
  _RenderTapBand(this._floor, this._face, this._across, this._inset)
    : super(null);

  double _floor;

  /// The least size of a target.
  set floor(double v) {
    if (v == _floor) return;
    _floor = v;
    markNeedsLayout();
  }

  double? _face;

  /// The height the space is measured from.
  set face(double? v) {
    if (v == _face) return;
    _face = v;
    markNeedsLayout();
  }

  double? _across;

  /// The width the space is measured from.
  set across(double? v) {
    if (v == _across) return;
    _across = v;
    markNeedsLayout();
  }

  double _inset;

  /// How far inside the nearest edge a tap counts.
  set inset(double v) {
    if (v == _inset) return;
    _inset = v;
  }

  double _airDown(double height) =>
      math.max(0, (_floor - (_face ?? height)) / 2);

  double _airAcross() {
    final across = _across;
    return across == null ? 0 : math.max(0, (_floor - across) / 2);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(height) ?? 0) + 2 * _airAcross();

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height) ?? 0) + 2 * _airAcross();

  @override
  double computeMinIntrinsicHeight(double width) {
    final h = child?.getMinIntrinsicHeight(width) ?? 0;
    return h + 2 * _airDown(h);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final h = child?.getMaxIntrinsicHeight(width) ?? 0;
    return h + 2 * _airDown(h);
  }

  BoxConstraints _inner(BoxConstraints constraints, double down) => constraints
      .deflate(EdgeInsets.symmetric(horizontal: _airAcross(), vertical: down));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    // The room depends on the face, so the face is measured first.
    final probe = child.getDryLayout(_inner(constraints, 0));
    final down = _airDown(probe.height);
    final face = child.getDryLayout(_inner(constraints, down));
    return constraints.constrain(
      Size(face.width + 2 * _airAcross(), face.height + 2 * down),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final down = _face == null ? null : _airDown(0);
    if (down != null) {
      child.layout(_inner(constraints, down), parentUsesSize: true);
    } else {
      child.layout(_inner(constraints, 0), parentUsesSize: true);
    }
    final air = down ?? _airDown(child.size.height);
    final side = _airAcross();
    size = constraints.constrain(
      Size(child.size.width + 2 * side, child.size.height + 2 * air),
    );
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - child.size.width) / 2,
      (size.height - child.size.height) / 2,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null || !size.contains(position)) return false;
    final at = (child.parentData! as BoxParentData).offset;
    final extent = child.size;
    double into(double v, double length) {
      final edge = math.min(_inset, length / 2);
      return v.clamp(edge, length - edge);
    }

    // Also inside the face, a tap on its rim lands [inset] in, so a control
    // standing just inside the rim reaches the band's edge unbroken.
    final local = position - at;
    final inside = Offset(
      into(local.dx, extent.width),
      into(local.dy, extent.height),
    );
    if (inside == local) return super.hitTest(result, position: position);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(inside),
      position: inside,
      hitTest: (result, _) => child.hitTest(result, position: inside),
    );
  }
}

/// Lets a tap beside or between small controls count for the nearest one, such
/// as for the tags in a field.
class MinimalTapReach extends SingleChildRenderObjectWidget {
  /// Lets the taps in its box count for the child's controls.
  const MinimalTapReach({
    super.key,
    this.inset = MinimalSpacing.s4,
    required Widget super.child,
  });

  /// How far inside the nearest edge such a tap counts.
  final double inset;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTapReach(inset);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTapReach).inset = inset;
}

/// The render object of a [MinimalTapReach].
class _RenderTapReach extends RenderProxyBox {
  /// Lets a tap count [inset] inside the nearest control.
  _RenderTapReach(this.inset);

  /// How far inside the nearest edge a tap counts.
  double inset;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.isEmpty) return false;
    if (size.contains(position) && super.hitTest(result, position: position)) {
      return true;
    }
    final part = _nearest(position);
    if (part == null) return false;
    double into(double v, double start, double length) {
      final edge = math.min(inset, length / 2);
      return v.clamp(start + edge, start + length - edge);
    }

    final inside = Offset(
      into(position.dx, part.left, part.width),
      into(position.dy, part.top, part.height),
    );
    if (inside == position) return false;
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(inside),
      position: inside,
      hitTest: (result, _) => super.hitTest(result, position: inside),
    );
  }

  // The part of the run nearest [position], in this box's coordinates: a
  // child of the run (a tag, the entry), else the run itself.
  Rect? _nearest(Offset position) {
    final run = child;
    if (run == null || !run.hasSize) return null;
    final parts = <Rect>[];
    run.visitChildren((part) {
      final at = part.parentData;
      if (part is RenderBox && part.hasSize && at is BoxParentData) {
        if (!part.size.isEmpty) parts.add(at.offset & part.size);
      }
    });
    if (parts.isEmpty) parts.add(Offset.zero & run.size);
    Rect? best;
    var least = double.infinity;
    for (final r in parts) {
      final dx = math.max(
        0.0,
        math.max(r.left - position.dx, position.dx - r.right),
      );
      final dy = math.max(
        0.0,
        math.max(r.top - position.dy, position.dy - r.bottom),
      );
      final d = dx * dx + dy * dy;
      if (d < least) {
        least = d;
        best = r;
      }
    }
    return best;
  }
}

/// Controls inside a small surface, such as the clear button of a field: as
/// wide as a target needs, but no taller than [height]. The [MinimalTapBand]
/// around the surface adds the rest.
Widget minimalInlineTargets(
  BuildContext context,
  Widget child, {
  double height = 0,
}) {
  final targets = RawTapTargets.of(context);
  return _BandTargets(
    targets: _BandTargets.maybeOf(context) ?? targets,
    child: RawTapTargetScope(
      targets: targets.copyWith(
        touch: Size(targets.touch.width, height),
        pointer: Size(targets.pointer.width, height),
      ),
      child: child,
    ),
  );
}

/// [target] for a screen reader, as tall as the space whose taps it gets under
/// [minimalInlineTargets]; elsewhere as it is.
Widget minimalInlineNode(BuildContext context, Widget target) {
  if (_BandTargets.maybeOf(context) == null) return target;
  return _BandNode(floor: minimalBandTapTargetHeight(context), child: target);
}

class _BandNode extends SingleChildRenderObjectWidget {
  const _BandNode({required this.floor, required Widget super.child});

  final double floor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBandNode(floor);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderBandNode).floor = floor;
}

class _RenderBandNode extends RenderProxyBox {
  _RenderBandNode(this._floor);

  double _floor;

  set floor(double v) {
    if (v == _floor) return;
    _floor = v;
    markNeedsSemanticsUpdate();
  }

  // The band's height, on the control's middle.
  @override
  Rect get semanticBounds => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: size.width,
    height: math.max(size.height, _floor),
  );

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }
}

/// The least height of a target around a surface, also under
/// [minimalInlineTargets].
double minimalBandTapTargetHeight(BuildContext context) =>
    _BandTargets.maybeOf(context)?.sizeOn().height ??
    minimalTapTargetHeight(context);

class _BandTargets extends InheritedWidget {
  const _BandTargets({required this.targets, required super.child});

  final RawTapTargets targets;

  static RawTapTargets? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BandTargets>()?.targets;

  @override
  bool updateShouldNotify(_BandTargets oldWidget) =>
      targets != oldWidget.targets;
}

/// [face], a surface with several controls, with the space that their targets
/// need.
Widget minimalTapStrip(BuildContext context, Widget face) =>
    MinimalTapBand(child: minimalInlineTargets(context, face));

/// The gap between two small buttons beside each other; 0 when their targets
/// already keep them apart.
double minimalArrowGap(BuildContext context) => math.max(
  0,
  MinimalSpacing.s8 -
      math.max(
        0,
        minimalTapTargetHeight(context) - MinimalChromeMetrics.controlSm,
      ),
);

/// Where the controls below it stand in their targets, unless they set it
/// themselves. Not exported.
class MinimalTapAlignment extends InheritedWidget {
  /// Places the controls below it by [alignment].
  const MinimalTapAlignment({
    super.key,
    required this.alignment,
    required super.child,
  });

  /// Where a control stands in its target.
  final AlignmentGeometry alignment;

  /// The alignment around [context], or null.
  static AlignmentGeometry? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<MinimalTapAlignment>()
      ?.alignment;

  @override
  bool updateShouldNotify(MinimalTapAlignment oldWidget) =>
      alignment != oldWidget.alignment;
}
