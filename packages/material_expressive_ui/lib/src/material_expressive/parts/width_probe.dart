/// Tells the content of a button whether the width of the button is fixed.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Finds out whether the width of a button is fixed, as in a button group.
class ExpressiveWidthProbe extends SingleChildRenderObjectWidget {
  /// Checks the width of [child].
  const ExpressiveWidthProbe({super.key, required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderWidthProbe();
}

/// Remembers whether the width is fixed.
class _RenderWidthProbe extends RenderProxyBox {
  bool _tight = false;

  /// The content that is laid out again when this changes.
  _RenderFillProbedWidth? client;

  @override
  void performLayout() {
    final tight = constraints.hasTightWidth;
    if (tight != _tight) {
      _tight = tight;
      // The client's constraints need not change with ours, so it is
      // re-laid out explicitly (the mutation LayoutBuilder also makes).
      invokeLayoutCallback<BoxConstraints>((_) => client?.markNeedsLayout());
    }
    super.performLayout();
  }
}

/// Fills the width of a button whose width is fixed, so that its content is
/// centred.
class ExpressiveFillProbedWidth extends SingleChildRenderObjectWidget {
  /// Fills the width with [child].
  const ExpressiveFillProbedWidth({super.key, required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderFillProbedWidth();
}

/// Fills the width when an [ExpressiveWidthProbe] above says that it is fixed.
class _RenderFillProbedWidth extends RenderProxyBox {
  _RenderWidthProbe? _probe;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    RenderObject? node = parent;
    while (node != null && node is! _RenderWidthProbe) {
      node = node.parent;
    }
    _probe = node as _RenderWidthProbe?;
    _probe?.client = this;
  }

  @override
  void detach() {
    if (_probe?.client == this) _probe!.client = null;
    _probe = null;
    super.detach();
  }

  @override
  void performLayout() {
    final fill = (_probe?._tight ?? false) && constraints.hasBoundedWidth;
    final inner = fill
        ? constraints.tighten(width: constraints.maxWidth)
        : constraints;
    size = (child!..layout(inner, parentUsesSize: true)).size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final fill = (_probe?._tight ?? false) && constraints.hasBoundedWidth;
    return child!.getDryLayout(
      fill ? constraints.tighten(width: constraints.maxWidth) : constraints,
    );
  }
}
