import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

/// Marks the content of a row, so that a [FrostedFlushEnd] knows where that of
/// the last row ends. For Frosted's own components.
class FrostedRowContent extends SingleChildRenderObjectWidget {
  /// Marks a child as the content of a row.
  const FrostedRowContent({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRowContent();
}

class _RenderRowContent extends RenderProxyBox implements RawPaintsNothing {
  /// The lowest edge of the content, in the coordinates of [ancestor].
  double? bottomIn(RenderObject ancestor) {
    final box = child;
    if (box == null || !box.hasSize) return null;
    double? bottom;
    void reach(RenderObject part) {
      if (part is! RenderBox || !part.hasSize) return;
      final rect = MatrixUtils.transformRect(
        part.getTransformTo(ancestor),
        Offset.zero & part.size,
      );
      bottom = bottom == null ? rect.bottom : math.max(bottom!, rect.bottom);
    }

    box.visitChildren(reach);
    if (bottom == null) reach(box);
    return bottom;
  }
}

/// Rows in a card, without the empty space below the content of the last one,
/// so that the card has the same padding at its top and its bottom. The last
/// row can still be pressed there. For Frosted's own components.
class FrostedFlushEnd extends SingleChildRenderObjectWidget {
  /// Rows without the space below the last one.
  const FrostedFlushEnd({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFlushEnd();
}

class _RenderFlushEnd extends RenderProxyBox implements RawPaintsNothing {
  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      size = constraints.smallest;
      return;
    }
    // The child (a column of rows, no flex) stands at its own height: a
    // parent that measures this and then stands it at what it measured (a
    // board's grid row) hands back a height without the room given back,
    // which the child still takes.
    box.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    var slack = _slack(box);
    if (box.size.height - slack > constraints.maxHeight) {
      // Taller than its room even with the room given back: laid out in it,
      // so the child reports its own overflow.
      box.layout(constraints, parentUsesSize: true);
      slack = _slack(box);
    }
    size = constraints.constrain(Size(box.size.width, box.size.height - slack));
  }

  /// The space below the content of the last row in [box].
  double _slack(RenderBox box) {
    double? lowest;
    void find(RenderObject o) {
      if (o is _RenderRowContent) {
        final b = o.bottomIn(this);
        if (b != null) lowest = lowest == null ? b : math.max(lowest!, b);
        return;
      }
      o.visitChildren(find);
    }

    // The rows' parts are laid out by now and do not change here; reading
    // a descendant's size (not only the child's) is allowed only inside a
    // layout callback.
    invokeLayoutCallback<BoxConstraints>((_) => box.visitChildren(find));
    final reach = lowest;
    return reach == null
        ? 0.0
        : (box.size.height - reach).clamp(0.0, box.size.height);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final box = child;
    if (box == null || !(Offset.zero & box.size).contains(position)) {
      return false;
    }
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
