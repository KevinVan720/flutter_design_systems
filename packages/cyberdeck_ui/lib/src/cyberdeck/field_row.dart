/// The row a field's words stand in with what is beside them.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The words of a field, its one [Expanded] child, and what stands beside them.
///
/// Beside several lines that keeps to the first, or with [CrossAxisAlignment.end] to
/// the last. What is higher than a line, as a button with its target may be, has as
/// much room over the words as under them, so that both have one middle.
class CyberdeckFieldRow extends Row {
  /// The words and what is beside them, in reading order.
  const CyberdeckFieldRow({
    super.key,
    required this.line,
    super.crossAxisAlignment = CrossAxisAlignment.start,
    super.children,
  });

  /// The height of a field with one line; null in a field that never has more, where
  /// all stands in the middle.
  final double? line;

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderFieldRow(
    line,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderFieldRow).line = line;
  }
}

class _RenderFieldRow extends RenderFlex {
  _RenderFieldRow(this._line, {super.crossAxisAlignment, super.textDirection});

  double? _line;
  set line(double? value) {
    if (value == _line) return;
    _line = value;
    markNeedsLayout();
  }

  static bool _isWords(RenderBox child) =>
      ((child.parentData! as FlexParentData).flex ?? 0) > 0;

  // The size, and the room over the words, as over them so under them; for real or
  // dry.
  ({Size size, double over, BoxConstraints words}) _measure(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    var beside = 0.0, highest = 0.0;
    late final RenderBox words;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_isWords(child)) {
        words = child;
      } else {
        final size = layoutChild(
          child,
          BoxConstraints(maxHeight: constraints.maxHeight),
        );
        beside += size.width;
        highest = math.max(highest, size.height);
      }
    }
    double over(double line) => math.max(0, (highest - line) / 2);
    final width = math.max(0.0, constraints.maxWidth - beside);
    final room = BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: math.max(
        0,
        constraints.maxHeight - 2 * over(_line ?? double.infinity),
      ),
    );
    final height = layoutChild(words, room).height;
    final top = over(_line ?? height);
    return (
      size: constraints.constrain(Size(constraints.maxWidth, height + 2 * top)),
      over: top,
      words: room,
    );
  }

  @override
  void performLayout() {
    final measured = _measure(constraints, ChildLayoutHelper.layoutChild);
    size = measured.size;
    final over = measured.over;
    final last = crossAxisAlignment == CrossAxisAlignment.end;
    final fromRight = textDirection == TextDirection.rtl;
    var x = fromRight ? size.width : 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final Size(:width, :height) = child.size;
      if (fromRight) x -= width;
      final line = _line;
      final middle = line == null
          ? size.height / 2
          : _isWords(child)
          ? (last ? size.height - over - height / 2 : over + height / 2)
          : (last ? size.height - over - line / 2 : over + line / 2);
      (child.parentData! as FlexParentData).offset = Offset(
        x,
        middle - height / 2,
      );
      if (!fromRight) x += width;
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final (:size, :over, words: room) = _measure(
      constraints,
      ChildLayoutHelper.dryLayoutChild,
    );
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (!_isWords(child)) continue;
      final own = child.getDryBaseline(room, baseline);
      return own == null ? null : own + over;
    }
    return null;
  }

  double _height(double width, double Function(RenderBox, double) of) {
    var beside = 0.0, highest = 0.0, words = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_isWords(child)) continue;
      final own = child.getMaxIntrinsicWidth(double.infinity);
      beside += own;
      highest = math.max(highest, of(child, own));
    }
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_isWords(child)) words = of(child, math.max(0, width - beside));
    }
    return words + math.max(0, highest - (_line ?? words));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (child, width) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (child, width) => child.getMaxIntrinsicHeight(width));
}
