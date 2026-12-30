/// Makes the tap target of a short control in a line of text wider, such as in a breadcrumb.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../backdrop_blur.dart' show RawPaintsNothing;

/// A render box with a tap target of [reachWidth], as far as there is space for it. It never goes past the middle to
/// the next target.
mixin LineReach on RenderBox {
  /// The smallest width of the tap target; 0 uses the box.
  double get reachWidth;

  /// The tap target.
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

  /// Sends a tap at [position] beside the box, but in its tap target, to the nearest place in the box.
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

/// Gives [child] a tap target of at least [width].
class LineTarget extends SingleChildRenderObjectWidget {
  /// Gives [child] a tap target of at least [width].
  const LineTarget({super.key, required this.width, required super.child});

  /// The smallest width of the tap target.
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

/// The render object of [LineTarget].
class RenderLineTarget extends RenderProxyBox
    with LineReach
    implements RawPaintsNothing {
  /// Creates it with a tap target of at least the given width.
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
