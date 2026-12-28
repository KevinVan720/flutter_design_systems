import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [child], words that grow heavier once they are chosen, at least as wide as
/// [label] in [heavier]: nothing beside them moves with the choice. Not
/// exported.
class WeHeldWidth extends SingleChildRenderObjectWidget {
  /// Holds the width of [label] in [heavier].
  const WeHeldWidth({
    super.key,
    required this.label,
    required this.heavier,
    required Widget super.child,
  });

  /// The words.
  final String label;

  /// How they are set once chosen.
  final TextStyle heavier;

  TextPainter _painter(BuildContext context) => TextPainter(
    text: TextSpan(
      text: label,
      style: DefaultTextStyle.of(context).style.merge(heavier),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
  );

  static (double, double) _widths(TextPainter painter) {
    painter.layout();
    final widths = (painter.minIntrinsicWidth, painter.maxIntrinsicWidth);
    painter.dispose();
    return widths;
  }

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeldWidth(_widths(_painter(context)));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHeldWidth).widths = _widths(_painter(context));
}

class _RenderHeldWidth extends RenderShiftedBox {
  _RenderHeldWidth(this._widths) : super(null);

  // Of its longest word, and of all of it on one line.
  (double, double) _widths;
  set widths((double, double) value) {
    if (value == _widths) return;
    _widths = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(super.computeMinIntrinsicWidth(height), _widths.$1);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(super.computeMaxIntrinsicWidth(height), _widths.$2);

  Size _sizeOf(BoxConstraints constraints, Size child) => constraints.constrain(
    Size(math.max(child.width, _widths.$2), child.height),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeOf(constraints, child!.getDryLayout(constraints.loosen()));

  @override
  void performLayout() {
    final child = this.child!
      ..layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeOf(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }
}
