import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'studio.dart';

/// Things to press side by side, as many as there are.
///
/// On a phone they are one row, pulled sideways. It starts on the page's words
/// and runs over the page's margins to the screen's edges, where it answers
/// too, inside [PageEdges]. In a wider window they go on in another line: a
/// mouse has nothing to pull with.
class ManyActs extends StatelessWidget {
  const ManyActs({super.key, required this.gap, required this.acts});

  final double gap;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    if (!context.isPhone) {
      return Wrap(spacing: gap, runSpacing: gap, children: acts);
    }
    final screen = MediaQuery.sizeOf(context).width;
    return LayoutBuilder(
      builder: (context, box) {
        // A phone's page has the same margin at both sides.
        final margin = math.max(0.0, (screen - box.maxWidth) / 2);
        return _OverMargins(
          margin: margin,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.symmetric(horizontal: margin),
            child: Row(spacing: gap, children: acts),
          ),
        );
      },
    );
  }
}

/// Round a whole page: a row in it that runs over the page's margins
/// ([ManyActs]) is pressed and pulled there too. Flutter asks a box only for
/// what lies inside its parent, and the parent ends at the margin.
class PageEdges extends SingleChildRenderObjectWidget {
  const PageEdges({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPageEdges();
}

class _RenderPageEdges extends RenderProxyBox {
  final Set<_RenderOverMargins> _rows = {};

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _rows.any((row) => row._hitInMargins(result, position, this)) ||
      super.hitTestChildren(result, position: position);
}

/// Lays its child out over the page's margins, [margin] wide at both sides, and
/// takes itself the room between them.
class _OverMargins extends SingleChildRenderObjectWidget {
  const _OverMargins({required this.margin, required Widget super.child});

  final double margin;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOverMargins(margin);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderOverMargins renderObject,
  ) => renderObject.margin = margin;
}

class _RenderOverMargins extends RenderShiftedBox {
  _RenderOverMargins(this._margin) : super(null);

  double _margin;
  set margin(double value) {
    if (value == _margin) return;
    _margin = value;
    markNeedsLayout();
  }

  _RenderPageEdges? _page;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! _RenderPageEdges) {
      above = above.parent;
    }
    _page = above as _RenderPageEdges?;
    _page?._rows.add(this);
  }

  @override
  void detach() {
    _page?._rows.remove(this);
    _page = null;
    super.detach();
  }

  bool _hitInMargins(
    BoxHitTestResult result,
    Offset position,
    RenderObject page,
  ) {
    final child = this.child!;
    return result.addWithPaintTransform(
      transform: child.getTransformTo(page),
      position: position,
      hitTest: (result, position) =>
          (position.dx < _margin || position.dx > child.size.width - _margin) &&
          child.hitTest(result, position: position),
    );
  }

  BoxConstraints _over(BoxConstraints constraints) {
    final width = constraints.maxWidth + 2 * _margin;
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: constraints.maxHeight,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(constraints.maxWidth, child!.getDryLayout(_over(constraints)).height),
  );

  @override
  void performLayout() {
    final child = this.child!..layout(_over(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(-_margin, 0);
    size = constraints.constrain(Size(constraints.maxWidth, child.size.height));
  }
}
