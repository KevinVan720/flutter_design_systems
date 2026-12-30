import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lets the buttons in the bar of a page be pressed while the page still
/// scrolls. Flutter itself only stops the scrolling then.
class OneBarReach extends SingleChildRenderObjectWidget {
  /// Around [child], a scroll view.
  const OneBarReach({super.key, required super.child});

  @override
  RenderBarReach createRenderObject(BuildContext context) => RenderBarReach();
}

/// The render object of a [OneBarReach].
class RenderBarReach extends RenderProxyBox {
  /// The bar in the scroll view, which sets itself here.
  RenderBox? bar;

  /// The nearest one around [node], if there is one.
  static RenderBarReach? of(RenderObject node) {
    for (var at = node.parent; at != null; at = at.parent) {
      if (at is RenderBarReach) return at;
      // The bar of a scroll view in this one is not this one's.
      if (at is RenderAbstractViewport && node.parent != at) return null;
    }
    return null;
  }

  // Whether the scroll view holds what is in it back from a tap.
  bool _holds(RenderBox bar) {
    for (var at = bar.parent; at != null && at != this; at = at.parent) {
      if (at is RenderIgnorePointer) return at.ignoring;
    }
    return false;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final bar = this.bar;
    if (bar != null && bar.attached && bar.hasSize && _holds(bar)) {
      result.addWithPaintTransform(
        transform: bar.getTransformTo(this),
        position: position,
        hitTest: (result, position) => bar.hitTest(result, position: position),
      );
    }
    // The scroll view hears it as well: it stops.
    return super.hitTest(result, position: position);
  }
}
