// A heading keeps its words whole at the reader's text size: where its longest word would not fit the width, the
// size steps down only as far as that word needs, never under the size as set.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'part_layout.dart' show neumorphicWidestWord;

/// The text scale for [text] in [style] across [width]: the reader's own, or less where its longest word would break in
/// two at it (at twice the text a sheet's "Neumorphism gallery" would break into "Neumorphis" and "m"). Never under no
/// scaling, so a word longer than the width at the size as set still breaks, as it would without this.
TextScaler neumorphicWholeWordScaler(
  BuildContext context,
  String text,
  TextStyle style,
  double width,
) {
  final scaler = MediaQuery.textScalerOf(context);
  if (!width.isFinite || width <= 0) return scaler;
  final widest = neumorphicWidestWord(text, style, textScaler: scaler);
  if (widest <= width) return scaler;
  final size = style.fontSize ?? 14;
  final reader = scaler.scale(size) / size;
  // A word's width grows with the scale; a pixel under the width keeps a rounded glyph advance from breaking it.
  return TextScaler.linear(math.max(1, reader * (width - 1) / widest));
}

/// [child], one text, laid out as given while its longest word fits the width;
/// where that word is wider (large text on a small button) the whole text is set
/// smaller, just enough for it, before the word breaks in two.
class NeumorphicWholeWords extends SingleChildRenderObjectWidget {
  /// Keeps the words of [child] whole.
  const NeumorphicWholeWords({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWholeWords();
}

class _RenderWholeWords extends RenderProxyBox {
  double _scale = 1;

  double _scaleIn(double width) {
    final child = this.child;
    if (child == null || !width.isFinite || width <= 0) return 1;
    final word = child.getMinIntrinsicWidth(double.infinity);
    return word > width ? width / word : 1;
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
    final scale = _scaleIn(constraints.maxWidth);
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
    _scale = _scaleIn(constraints.maxWidth);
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
