/// How far a tap reaches on a control in a line of words, the step of a
/// breadcrumb: no wider than its words, it takes the room beside them.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../backdrop_blur.dart' show RawPaintsNothing;

/// A target whose taps reach past its own box, to [reachWidth] in all: as far at
/// both sides as its line has room, and never past the middle between it and the
/// next target.
mixin LineReach on RenderBox {
  /// The least width a tap reaches; 0 for a box that is its own target.
  double get reachWidth;

  /// Where a tap reaches it, in its own coordinates.
  Rect get reach {
    final own = Offset.zero & size;
    final more = reachWidth - size.width;
    if (more <= 0) return own;
    // The room at each side, in every box round it up to the line with the next
    // target: a box lets no tap past itself.
    var left = double.infinity, right = double.infinity;
    RenderObject child = this;
    for (var up = parent; up is RenderBox && up.hasSize; up = up.parent) {
      final line = up;
      final at = _across(this, line);
      if (at == null) break;
      left = math.min(left, at.left);
      right = math.min(right, line.size.width - at.right);
      var hasNext = false;
      line.visitChildren((beside) {
        if (identical(beside, child)) return;
        final next = _targetIn(beside);
        final there = next == null ? null : _across(next, line);
        if (there == null) return;
        hasNext = true;
        if (there.top >= at.bottom || there.bottom <= at.top) return;
        if (there.right <= at.left) {
          left = math.min(left, (at.left - there.right) / 2);
        } else if (there.left >= at.right) {
          right = math.min(right, (there.left - at.right) / 2);
        }
      });
      if (hasNext || left <= 0 && right <= 0) break;
      child = line;
    }
    left = math.max(0, left);
    right = math.max(0, right);
    final before = math.min(left, math.max(more / 2, more - right));
    final after = math.min(right, more - before);
    return Rect.fromLTRB(-before, 0, size.width + after, size.height);
  }

  // Where [box] is in [line]; null where it is turned or squeezed to nothing.
  static Rect? _across(RenderBox box, RenderBox line) {
    if (!box.hasSize) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(line),
      Offset.zero & box.size,
    );
  }

  static LineReach? _targetIn(RenderObject under) {
    if (under is LineReach && under.reachWidth > 0) return under;
    LineReach? found;
    under.visitChildren((child) => found ??= _targetIn(child));
    return found;
  }

  /// Sends a tap at [position], beside the box and in its [reach], to where the
  /// box is nearest: [hit] tests it there.
  bool hitBeside(
    BoxHitTestResult result,
    Offset position,
    bool Function(BoxHitTestResult result, Offset position) hit,
  ) {
    if (reachWidth <= size.width || size.isEmpty) return false;
    if (position.dx < size.width - reachWidth || position.dx > reachWidth) {
      return false;
    }
    if (!reach.contains(position)) return false;
    final inside = Offset(
      position.dx.clamp(0.0, math.max(0.0, size.width - 0.5)),
      position.dy,
    );
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(inside),
      position: inside,
      hitTest: (result, _) => hit(result, inside),
    );
  }
}

/// Gives [child], a control in a line of words, the taps beside it, up to [width]
/// in all, and a screen reader's outline as wide.
class LineTarget extends SingleChildRenderObjectWidget {
  /// Reaches [width] round [child].
  const LineTarget({super.key, required this.width, required super.child});

  /// The least width a tap reaches.
  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderLineTarget(width);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderLineTarget renderObject,
  ) => renderObject.reachWidth = width;
}

/// [LineTarget]'s render object.
class RenderLineTarget extends RenderProxyBox
    with LineReach
    implements RawPaintsNothing {
  /// Reaches [_reachWidth] round its child.
  RenderLineTarget(this._reachWidth);

  @override
  double get reachWidth => _reachWidth;
  double _reachWidth;
  set reachWidth(double value) {
    if (_reachWidth == value) return;
    _reachWidth = value;
    markNeedsSemanticsUpdate();
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      super.hitTest(result, position: position) ||
      hitBeside(
        result,
        position,
        (result, position) => super.hitTest(result, position: position),
      );

  @override
  Rect get semanticBounds => reach;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }
}
