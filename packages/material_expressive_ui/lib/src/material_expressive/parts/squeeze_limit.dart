/// How narrow a button can get while the one beside it is pressed.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Sets how narrow the button in it can get.
class ExpressiveSqueezeLimitScope extends InheritedWidget {
  /// At least [minWidth] for the button in [child].
  const ExpressiveSqueezeLimitScope({
    super.key,
    required this.minWidth,
    required super.child,
  });

  /// The least width.
  final double minWidth;

  /// The least width from the nearest one above; null when there is none.
  static double? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ExpressiveSqueezeLimitScope>()
      ?.minWidth;

  @override
  bool updateShouldNotify(ExpressiveSqueezeLimitScope oldWidget) =>
      minWidth != oldWidget.minWidth;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('minWidth', minWidth));
  }
}

/// Marks how narrow a button of a group can get.
class ExpressiveSqueezeLimit extends SingleChildRenderObjectWidget {
  /// At least [minWidth] for [child].
  const ExpressiveSqueezeLimit({
    super.key,
    required this.minWidth,
    required super.child,
  });

  /// The least width.
  final double minWidth;

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderSqueezeFloor(minWidth);

  @override
  void updateRenderObject(BuildContext context, RenderProxyBox renderObject) {
    (renderObject as _RenderSqueezeFloor).minWidth = minWidth;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('minWidth', minWidth));
  }
}

class _RenderSqueezeFloor extends RenderProxyBox {
  _RenderSqueezeFloor(this._floor);

  double get minWidth => _floor;
  double _floor;
  set minWidth(double value) {
    if (value == _floor) return;
    _floor = value;
    // The group reads it while it lays its members out.
    markParentNeedsLayout();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('minWidth', minWidth));
  }
}

/// How narrow a button of a group can get; null when nothing marks it.
double? expressiveSqueezeLimitOf(RenderBox member) {
  RenderObject? node = member;
  for (var hop = 0; hop < 8 && node != null; hop++) {
    if (node is _RenderSqueezeFloor) return node.minWidth;
    node = node is RenderObjectWithChildMixin ? node.child : null;
  }
  return null;
}
