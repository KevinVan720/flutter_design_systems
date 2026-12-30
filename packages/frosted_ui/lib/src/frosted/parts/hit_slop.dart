import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Puts a tap target of at least [target] round a control
/// ([RawTapTargetPadding]). It takes up space, so that the tap targets of two
/// controls don't overlap.
///
/// The control is where the nearest [FrostedTargetSide] says, or else at
/// [alignment] or in the middle. For Frosted's own components.
class FrostedHitSlop extends StatelessWidget {
  /// Puts a tap target round [child].
  const FrostedHitSlop({
    required this.child,
    this.target,
    this.alignment,
    super.key,
  });

  /// The control.
  final Widget child;

  /// The smallest size of the tap target; null uses that of the platform.
  final double? target;

  /// Where the control is in its tap target; null is in the middle.
  final AlignmentDirectional? alignment;

  @override
  Widget build(BuildContext context) => RawTapTargetPadding(
    minSize: switch (target) {
      final side? => Size.square(side),
      null => _least(context),
    },
    alignment:
        FrostedTargetSide.maybeOf(context) ??
        alignment ??
        AlignmentDirectional.center,
    child: child,
  );

  // The least target in force, which has no width in a line of words
  // ([RawTapTargets.inLine]).
  static Size _least(BuildContext context) {
    final height = FrostedBreakpoints.hitTargetOf(context);
    final width = RawTapTargets.maybeOf(context)
        ?.sizeOn(RawPlatformScope.of(context))
        .width;
    return Size(width ?? height, height);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('target', target))
      ..add(DiagnosticsProperty<AlignmentDirectional>('alignment', alignment));
  }
}

/// Makes the background of a field ([well]) at least as high as a tap target.
/// With the compact density it is therefore 40 high for a finger and 36 for the
/// pointer. For Frosted's own components.
Widget frostedFieldFloor(BuildContext context, Widget well) => ConstrainedBox(
  constraints: BoxConstraints(
    minHeight: FrostedBreakpoints.hitTargetOf(context),
  ),
  child: well,
);

/// Says where the controls in [child] are in their tap targets
/// ([FrostedHitSlop]), as at the end for the switch of a settings row, so that
/// they stay in line with the other content. For Frosted's own components.
class FrostedTargetSide extends InheritedWidget {
  /// Aligns the controls in [child] to [alignment].
  const FrostedTargetSide({
    required this.alignment,
    required super.child,
    super.key,
  });

  /// Where a control is in its tap target.
  final AlignmentDirectional alignment;

  /// The alignment from the nearest one; null without one.
  static AlignmentDirectional? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FrostedTargetSide>()?.alignment;

  @override
  bool updateShouldNotify(FrostedTargetSide oldWidget) =>
      alignment != oldWidget.alignment;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<AlignmentDirectional>('alignment', alignment),
    );
  }
}

/// The line of a text field, which can be pressed over the whole height of its
/// background, inside a [FrostedFieldLineBox]. A screen reader reads the same
/// area as the field, with [label].
///
/// With [ownNode] false the line belongs to a field that already has a name.
/// For Frosted's own components.
class FrostedFieldTarget extends SingleChildRenderObjectWidget {
  /// A line that is read as [label].
  const FrostedFieldTarget({
    required Widget child,
    this.label,
    this.ownNode = true,
    super.key,
  }) : super(child: child);

  /// Its name for a screen reader.
  final String? label;

  /// Whether a screen reader reads the line itself as the field.
  final bool ownNode;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFieldLine(label, Directionality.maybeOf(context), ownNode);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderFieldLine)
      ..label = label
      ..textDirection = Directionality.maybeOf(context)
      ..ownNode = ownNode;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(DiagnosticsProperty<bool>('ownNode', ownNode));
  }
}

/// The area in which a press reaches the line of a text field
/// ([FrostedFieldTarget]), from the top to the bottom of its background. For
/// Frosted's own components.
class FrostedFieldLineBox extends SingleChildRenderObjectWidget {
  /// An area round the line in its child.
  const FrostedFieldLineBox({
    required Widget child,
    this.across = false,
    super.key,
  }) : super(child: child);

  /// Whether the area also covers the sides of a line that is narrower than the
  /// field, as in a field for a number.
  final bool across;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFieldRoom(across);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFieldRoom).across = across;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('across', value: across, ifTrue: 'across'));
  }
}

class _RenderFieldRoom extends RenderProxyBox implements RawPaintsNothing {
  _RenderFieldRoom(this._across);

  bool get across => _across;
  bool _across;
  set across(bool value) {
    if (value == _across) return;
    _across = value;
    // The line reads it as it is painted.
    markNeedsPaint();
  }

  // The line in this room: the first one under it, not in a room of its own.
  _RenderFieldLine? _line() {
    _RenderFieldLine? found;
    void visit(RenderObject child) {
      if (found != null || child is _RenderFieldRoom) return;
      if (child is _RenderFieldLine) {
        found = child;
        return;
      }
      child.visitChildren(visit);
    }

    visitChildren(visit);
    return found;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (across) return _hitAcross(result, position);
    if (super.hitTest(result, position: position)) return true;
    if (!size.contains(position)) return false;
    final line = _line();
    if (line == null || !line.hasSize || !line.attached) return false;
    final toLine = line.getTransformTo(this);
    if (toLine.invert() == 0) return false;
    final at = MatrixUtils.transformPoint(toLine, position);
    final onLine = Offset(
      at.dx.clamp(0.0, math.max(0.0, line.size.width - 0.5)),
      line.size.height / 2,
    );
    return result.addWithRawTransform(
      transform: toLine,
      position: position,
      hitTest: (result, _) => line.hitTest(result, position: onLine),
    );
  }

  /// Finds the nearest point of the line for a press anywhere in the area.
  bool _hitAcross(BoxHitTestResult result, Offset position) {
    if (!size.contains(position)) return false;
    final line = _line();
    if (line == null || !line.hasSize || !line.attached) {
      return super.hitTest(result, position: position);
    }
    final box = MatrixUtils.transformRect(
      line.getTransformTo(this),
      Offset.zero & line.size,
    );
    return super.hitTest(
      result,
      position: Offset(
        position.dx.clamp(box.left, math.max(box.left, box.right - 0.5)),
        position.dy >= box.top && position.dy < box.bottom
            ? position.dy
            : box.center.dy,
      ),
    );
  }
}

/// A tap target at least [height] high round a small [child], as a tag with a
/// button to remove it. A press above or below the child counts as one on its
/// middle. For Frosted's own components.
class FrostedTargetLane extends StatelessWidget {
  /// Puts a tap target round [child].
  const FrostedTargetLane({required this.child, this.height, super.key});

  /// What is in the tap target.
  final Widget child;

  /// The smallest height; null uses that of the platform.
  final double? height;

  @override
  Widget build(BuildContext context) => _Lane(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: height ?? FrostedBreakpoints.hitTargetOf(context),
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('height', height));
  }
}

class _Lane extends SingleChildRenderObjectWidget {
  const _Lane({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLane();
}

class _RenderLane extends RenderProxyBox implements RawPaintsNothing {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    if (!size.contains(position)) return false;
    return super.hitTest(
      result,
      position: Offset(position.dx, size.height / 2),
    );
  }
}

/// A button in a [FrostedTargetLane], which a screen reader shows as high as
/// its tap target. For Frosted's own components.
class FrostedLaneKey extends SingleChildRenderObjectWidget {
  /// Marks a child as a button in a [FrostedTargetLane].
  const FrostedLaneKey({required Widget child, super.key})
    : super(child: child);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLaneKey();
}

class _RenderLaneKey extends RenderProxyBox implements RawPaintsNothing {
  _RenderLane? get _lane {
    for (var node = parent; node != null; node = node.parent) {
      if (node is _RenderLane) return node;
    }
    return null;
  }

  /// The area of the button over the whole height of the tap target, in the
  /// units of this box.
  Rect get _reach {
    final own = Offset.zero & size;
    final lane = _lane;
    if (lane == null || !lane.hasSize) return own;
    final toLane = getTransformTo(lane);
    if (toLane.invert() == 0) return own;
    final box = MatrixUtils.transformRect(toLane, Offset.zero & lane.size);
    return Rect.fromLTRB(
      0,
      math.min(0, box.top),
      size.width,
      math.max(size.height, box.bottom),
    );
  }

  Rect? _reported;

  @override
  Rect get semanticBounds => _reach;

  @override
  void paint(PaintingContext context, Offset offset) {
    // The lane can change height without this key laying out again: the
    // node follows it.
    final reach = _reach;
    if (_reported != reach) {
      _reported = reach;
      markNeedsSemanticsUpdate();
    }
    super.paint(context, offset);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }
}

class _RenderFieldLine extends RenderProxyBox implements RawPaintsNothing {
  _RenderFieldLine(this._label, this._textDirection, this._ownNode);

  bool _ownNode;
  set ownNode(bool value) {
    if (value == _ownNode) return;
    _ownNode = value;
    markNeedsSemanticsUpdate();
  }

  String? _label;
  set label(String? value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  _RenderFieldRoom? get _room {
    for (var node = parent; node != null; node = node.parent) {
      if (node is _RenderFieldRoom) return node;
    }
    return null;
  }

  /// The area of the line over the whole height of the field, in the units of
  /// this box, and over its whole width with [_RenderFieldRoom.across].
  Rect get _reach {
    final own = Offset.zero & size;
    final room = _room;
    if (room == null || !room.hasSize) return own;
    final toRoom = getTransformTo(room);
    if (toRoom.invert() == 0) return own;
    final box = MatrixUtils.transformRect(toRoom, Offset.zero & room.size);
    return Rect.fromLTRB(
      room.across ? math.min(0, box.left) : 0,
      math.min(0, box.top),
      room.across ? math.max(size.width, box.right) : size.width,
      math.max(size.height, box.bottom),
    );
  }

  Rect? _reported;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!hasSize || !_reach.contains(position)) return false;
    // Brought onto the line, whose own test checks its size: over or under
    // it, onto its middle (what draws the line may stand a pixel or two off
    // its box, centred on its capitals).
    final inside = Offset(
      position.dx.clamp(0.0, math.max(0.0, size.width - 0.5)),
      position.dy >= 0 && position.dy < size.height
          ? position.dy
          : size.height / 2,
    );
    // Inside the line's box but past the editable in it (a line centred on
    // its capitals stands taller than the editable it holds): onto the
    // line's middle too.
    if (hitTestChildren(result, position: inside) ||
        (inside.dy != size.height / 2 &&
            hitTestChildren(
              result,
              position: Offset(inside.dx, size.height / 2),
            ))) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }

  @override
  Rect get semanticBounds => _reach;

  @override
  void paint(PaintingContext context, Offset offset) {
    // The room can change height without this line laying out again (a
    // trailing part coming): the node follows it.
    final reach = _reach;
    if (_reported != reach) {
      _reported = reach;
      markNeedsSemanticsUpdate();
    }
    super.paint(context, offset);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (!_ownNode) return;
    config.isSemanticBoundary = true;
    final label = _label;
    if (label != null && label.isNotEmpty) {
      config
        ..label = label
        ..textDirection = _textDirection;
    }
  }
}

/// Gives the controls in [child] the tap targets for a finger on every
/// platform, as in the text field of a chat, which has one size everywhere. For
/// Frosted's own components.
class FrostedTouchTargets extends StatelessWidget {
  /// Gives [child] tap targets for a finger.
  const FrostedTouchTargets({required this.child, super.key});

  /// The field.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTapTargetScope(
    targets:
        (RawTapTargets.maybeOf(context) ??
                FrostedTheme.maybeOf(context)?.tapTargetsAtDensity ??
                FrostedThemeData.defaultTapTargets)
            .copyWith(input: RawInput.touch),
    child: child,
  );
}
