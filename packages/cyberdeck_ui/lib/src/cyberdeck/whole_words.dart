/// Words that break only between words.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [child], one text, laid out as given while its longest word fits the width;
/// where that word is wider (large text on a small button) the whole text is set
/// smaller, just enough for it, before the word breaks in two.
class CyberdeckWholeWords extends SingleChildRenderObjectWidget {
  /// Keeps the words of [child] whole.
  const CyberdeckWholeWords({
    super.key,
    this.fitsHeight = false,
    required Widget super.child,
  });

  /// Whether [child] is set smaller, too, where it is higher than the box: all
  /// of it stands in a box of a given height.
  final bool fitsHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWholeWords(fitsHeight: fitsHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderWholeWords).fitsHeight = fitsHeight;
}

class _RenderWholeWords extends RenderProxyBox {
  _RenderWholeWords({required this._fitsHeight});

  bool _fitsHeight;
  set fitsHeight(bool value) {
    if (value == _fitsHeight) return;
    _fitsHeight = value;
    markNeedsLayout();
  }

  double _scale = 1;

  double _scaleIn(double width) {
    final child = this.child;
    if (child == null || !width.isFinite || width <= 0) return 1;
    final word = child.getMinIntrinsicWidth(double.infinity);
    return word > width ? width / word : 1;
  }

  double _scaleFor(BoxConstraints box) {
    final scale = _scaleIn(box.maxWidth);
    final child = this.child;
    if (!_fitsHeight || child == null || !box.hasBoundedHeight) return scale;
    double highAt(double scale) =>
        child.getMaxIntrinsicHeight(box.maxWidth / scale) * scale;
    final height = highAt(scale);
    if (height <= box.maxHeight) return scale;
    // Set smaller by so much it fits. It has more room beside it then, so it
    // may take fewer lines: the largest size that fits lies between the two.
    var fits = scale * box.maxHeight / height, over = scale;
    for (var step = 0; step < 6; step++) {
      final middle = (fits + over) / 2;
      highAt(middle) <= box.maxHeight ? fits = middle : over = middle;
    }
    return fits;
  }

  double _heightIn(double width, double Function(double width) heightOf) {
    final scale = _scaleIn(width);
    return heightOf(width / scale) * scale;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _heightIn(width, super.computeMinIntrinsicHeight);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _heightIn(width, super.computeMaxIntrinsicHeight);

  BoxConstraints _inside(BoxConstraints box, double scale) =>
      scale == 1 ? box : BoxConstraints(maxWidth: box.maxWidth / scale);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final scale = _scaleFor(constraints);
    return constraints.constrain(
      child.getDryLayout(_inside(constraints, scale)) * scale,
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    _scale = _scaleFor(constraints);
    child.layout(_inside(constraints, _scale), parentUsesSize: true);
    size = constraints.constrain(child.size * _scale);
  }

  Matrix4 get _transform {
    final drawn = child!.size * _scale;
    return Matrix4.translationValues(
      (size.width - drawn.width) / 2,
      (size.height - drawn.height) / 2,
      0,
    )..scaleByDouble(_scale, _scale, 1, 1);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = child?.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return (size.height - child!.size.height * _scale) / 2 + distance * _scale;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (_scale != 1) transform.multiply(_transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      child != null &&
      result.addWithPaintTransform(
        transform: _scale == 1 ? null : _transform,
        position: position,
        hitTest: (result, position) =>
            child!.hitTest(result, position: position),
      );
}
