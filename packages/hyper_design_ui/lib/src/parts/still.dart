import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// Not exported.

/// Round a scroll view: lets the bar at the page's top be pressed while the
/// page glides.
///
/// Flutter lets nothing inside a scroll view be pressed then, so that a tap
/// only stops it. That is right for a row, which goes by under the finger, and
/// wrong for a bar, which stands still.
class HyperStillReach extends SingleChildRenderObjectWidget {
  /// Round the scroll view that is [child].
  const HyperStillReach({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderReach();
}

class _RenderReach extends RenderProxyBox {
  final Set<HyperStill> _still = {};

  // What stands still is asked first, and the scroll view after it, so that a
  // drag that begins on the bar moves the page as ever.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var hit = false;
    for (final sliver in _still) {
      hit = hit || sliver._isCutOff && _hits(sliver, result, position);
    }
    return super.hitTestChildren(result, position: position) || hit;
  }

  bool _hits(HyperStill sliver, BoxHitTestResult result, Offset position) =>
      result.addWithPaintTransform(
        transform: sliver.getTransformTo(this),
        position: position,
        hitTest: (result, at) => sliver.hitTest(
          SliverHitTestResult.wrap(result),
          mainAxisPosition: at.dy,
          crossAxisPosition: at.dx,
        ),
      );
}

/// A sliver of a page that goes down, which stands still while the page
/// glides and can be pressed then.
mixin HyperStill on RenderSliver {
  _RenderReach? _reach;

  // The way up to the scroll view's edge, but not out of another one: a page
  // inside a page glides with it.
  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var views = 0;
    RenderObject? up = parent;
    while (up != null && up is! _RenderReach && views < 2) {
      if (up is RenderAbstractViewport) views++;
      up = up.parent;
    }
    if (up is _RenderReach && views == 1) _reach = up.._still.add(this);
  }

  @override
  void detach() {
    _reach?._still.remove(this);
    _reach = null;
    super.detach();
  }

  // Whether the scroll view keeps every press out now, and the app doesn't
  // keep them from this sliver itself.
  bool get _isCutOff {
    if (constraints.axisDirection != AxisDirection.down) return false;
    RenderObject? up = parent;
    while (up != null && up is! RenderAbstractViewport) {
      if (up is RenderSliverIgnorePointer && up.ignoring) return false;
      up = up.parent;
    }
    while (up != null && up != _reach) {
      if (up is RenderIgnorePointer && up.ignoring) return true;
      up = up.parent;
    }
    return false;
  }
}
