/// [RawChartBounds], which keeps a chart inside its space.
///
/// {@category Data display}
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Makes a chart fit in any space, however small. The chart gets lower first,
/// down to [minPlotHeight]; what still doesn't fit is cut off, without an
/// overflow error.
///
/// Put the chart in a [Flexible] in the [Column] that also holds its legend,
/// and give its height as [plotHeight] or [plotAspectRatio].
///
/// A [LayoutBuilder] in [child] must build the same widgets at every height, or
/// they lose their state.
///
/// ```dart
/// RawChartBounds(
///   plotHeight: 240,
///   child: Column(
///     mainAxisSize: MainAxisSize.min,
///     children: [
///       Flexible(child: SizedBox(height: 240, child: revenuePlot)),
///       const Text('Revenue'),
///     ],
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawChartBounds extends SingleChildRenderObjectWidget {
  /// Fits [child] into the space there is.
  const RawChartBounds({
    super.key,
    this.plotHeight = 0,
    this.plotAspectRatio,
    this.minPlotHeight = 96,
    this.minWidth = 48,
    required Widget super.child,
  }) : assert(plotHeight >= 0),
       assert(plotAspectRatio == null || plotAspectRatio > 0),
       assert(minPlotHeight >= 0),
       assert(minWidth >= 0);

  /// The height of the chart in [child]; 0 when nothing in it can get lower.
  final double plotHeight;

  /// The width of the chart divided by its height, for one in an [AspectRatio];
  /// null uses [plotHeight].
  final double? plotAspectRatio;

  /// The height down to which the chart gets lower, before the child is cut
  /// off.
  final double minPlotHeight;

  /// The width below which the child is cut off and doesn't get narrower.
  final double minWidth;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderChartBounds(
    plotHeight: plotHeight,
    plotAspectRatio: plotAspectRatio,
    minPlotHeight: minPlotHeight,
    minWidth: minWidth,
    textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
  );

  @override
  void updateRenderObject(BuildContext context, RenderBox renderObject) {
    (renderObject as _RenderChartBounds)
      ..plotHeight = plotHeight
      ..plotAspectRatio = plotAspectRatio
      ..minPlotHeight = minPlotHeight
      ..minWidth = minWidth
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('plotHeight', plotHeight, defaultValue: 0.0))
      ..add(
        DoubleProperty('plotAspectRatio', plotAspectRatio, defaultValue: null),
      )
      ..add(DoubleProperty('minPlotHeight', minPlotHeight, defaultValue: 96.0))
      ..add(DoubleProperty('minWidth', minWidth, defaultValue: 48.0));
  }
}

class _RenderChartBounds extends RenderShiftedBox {
  _RenderChartBounds({
    required this._plotHeight,
    required this._plotAspectRatio,
    required this._minPlotHeight,
    required this._minWidth,
    required this._textDirection,
  }) : super(null);

  double _plotHeight;
  set plotHeight(double value) {
    if (value == _plotHeight) return;
    _plotHeight = value;
    markNeedsLayout();
  }

  double? _plotAspectRatio;
  set plotAspectRatio(double? value) {
    if (value == _plotAspectRatio) return;
    _plotAspectRatio = value;
    markNeedsLayout();
  }

  double _minPlotHeight;
  set minPlotHeight(double value) {
    if (value == _minPlotHeight) return;
    _minPlotHeight = value;
    markNeedsLayout();
  }

  double _minWidth;
  set minWidth(double value) {
    if (value == _minWidth) return;
    _minWidth = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  // The child's width is the box's, or [_minWidth]; its height is its own.
  BoxConstraints _free(BoxConstraints c) {
    final narrow = c.maxWidth < _minWidth;
    return BoxConstraints(
      minWidth: narrow && c.hasTightWidth ? _minWidth : c.minWidth,
      maxWidth: narrow ? _minWidth : c.maxWidth,
      minHeight: c.minHeight,
    );
  }

  // How much shorter the plot gets before the child is cut.
  double _give(BoxConstraints c) {
    final ratio = _plotAspectRatio;
    final plot = ratio == null
        ? _plotHeight
        : c.hasBoundedWidth
        ? math.max(c.maxWidth, _minWidth) / ratio
        : 0.0;
    return math.max(0, plot - _minPlotHeight);
  }

  // The constraints to lay the child out again in, given the [height] it
  // takes with all it wants: its own when it fits, as without this widget
  // (a child that fills its box still does); shorter when its plot gives way;
  // null when it stands as it is.
  BoxConstraints? _again(BoxConstraints c, double height) {
    if (!c.hasBoundedHeight) return null;
    if (height <= c.maxHeight + precisionErrorTolerance) {
      return c.maxWidth < _minWidth ? null : c;
    }
    final give = _give(c);
    if (give == 0) return null;
    return _free(
      c,
    ).copyWith(minHeight: 0, maxHeight: math.max(c.maxHeight, height - give));
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      child?.getMinIntrinsicWidth(double.infinity) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      child?.getMaxIntrinsicWidth(double.infinity) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      child?.getMinIntrinsicHeight(math.max(width, _minWidth)) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child?.getMaxIntrinsicHeight(math.max(width, _minWidth)) ?? 0;

  (BoxConstraints, Size) _dry(RenderBox child, BoxConstraints constraints) {
    final free = _free(constraints);
    final size = child.getDryLayout(free);
    final again = _again(constraints, size.height);
    if (again == null) return (free, size);
    return (again, child.getDryLayout(again));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(_dry(child, constraints).$2);
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    return child.getDryBaseline(_dry(child, constraints).$1, baseline);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_free(constraints), parentUsesSize: true);
    if (_again(constraints, child.size.height) case final again?) {
      child.layout(again, parentUsesSize: true);
    }
    size = constraints.constrain(child.size);
    // Cut from the reading start.
    final dx = size.width - child.size.width;
    (child.parentData! as BoxParentData).offset = Offset(
      _textDirection == TextDirection.rtl && dx < 0 ? dx : 0,
      0,
    );
  }

  bool get _cut {
    final child = this.child;
    return child != null &&
        (child.size.width > size.width + precisionErrorTolerance ||
            child.size.height > size.height + precisionErrorTolerance);
  }

  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty || !_cut) {
      _clip.layer = null;
      if (!size.isEmpty) super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _cut ? Offset.zero & size : null;

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
