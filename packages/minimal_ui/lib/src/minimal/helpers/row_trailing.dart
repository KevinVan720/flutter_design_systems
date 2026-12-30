import 'dart:math' as math;

import 'slots.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Marks what stands at the end of a list row. A menu button there has no
/// border. Not exported.
class MinimalRowTrailing extends InheritedWidget {
  /// Marks [child] as the end of a list row.
  const MinimalRowTrailing({super.key, required super.child});

  /// Whether [context] is at the end of a list row.
  static bool inRow(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MinimalRowTrailing>() != null;

  @override
  bool updateShouldNotify(MinimalRowTrailing oldWidget) => false;
}

/// The title of a list row and what stands at its end, which gets at most
/// [endShare] of the width. Not exported.
class MinimalRowLine extends MultiChildRenderObjectWidget {
  /// [title], then [end].
  MinimalRowLine({
    super.key,
    required Widget title,
    required Widget end,
    required this.gap,
    this.endShare = 2 / 3,
  }) : super(children: [title, end]);

  /// The gap between them.
  final double gap;

  /// The largest share of the width for the end.
  final double endShare;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRowLine(
    gap: gap,
    endShare: endShare,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderRowLine)
      ..gap = gap
      ..endShare = endShare
      ..textDirection = Directionality.of(context);
  }
}

class _RowLineParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderRowLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RowLineParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RowLineParentData> {
  _RenderRowLine({
    required this._gap,
    required this._endShare,
    required this._textDirection,
  });

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _endShare;
  set endShare(double value) {
    if (value == _endShare) return;
    _endShare = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _title => firstChild!;
  RenderBox get _end => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RowLineParentData) {
      child.parentData = _RowLineParentData();
    }
  }

  /// The largest width for the end in a row of [width].
  double _endMax(double width) =>
      width.isFinite ? math.max(0, (width - _gap) * _endShare) : width;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _title.getMinIntrinsicWidth(height) +
      _gap +
      _end.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _title.getMaxIntrinsicWidth(height) +
      _gap +
      _end.getMaxIntrinsicWidth(height);

  double _height(double width, double Function(RenderBox, double) of) {
    final end = math.min(
      _end.getMaxIntrinsicWidth(double.infinity),
      _endMax(width),
    );
    final title = width.isFinite
        ? math.max(0.0, width - _gap - end)
        : double.infinity;
    return math.max(of(_title, title), of(_end, end));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMaxIntrinsicHeight(w));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  ({Size end, Size title, Size size}) _measure(
    BoxConstraints constraints,
    Size Function(RenderBox, BoxConstraints) lay,
  ) {
    final width = constraints.maxWidth;
    final end = lay(
      _end,
      BoxConstraints(
        maxWidth: _endMax(width),
        maxHeight: constraints.maxHeight,
      ),
    );
    final titleWidth = width.isFinite
        ? math.max(0.0, width - _gap - end.width)
        : null;
    final title = lay(
      _title,
      titleWidth == null
          ? BoxConstraints(maxHeight: constraints.maxHeight)
          : BoxConstraints.tightFor(width: titleWidth)
                .enforce(BoxConstraints(maxHeight: constraints.maxHeight)),
    );
    final size = constraints.constrain(
      Size(
        width.isFinite ? width : title.width + _gap + end.width,
        math.max(title.height, end.height),
      ),
    );
    return (end: end, title: title, size: size);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, (child, c) => child.getDryLayout(c)).size;

  @override
  void performLayout() {
    final m = _measure(constraints, (child, c) {
      child.layout(c, parentUsesSize: true);
      return child.size;
    });
    size = m.size;
    final rtl = _textDirection == TextDirection.rtl;
    (_title.parentData! as _RowLineParentData).offset = Offset(
      rtl ? size.width - m.title.width : 0,
      (size.height - m.title.height) / 2,
    );
    (_end.parentData! as _RowLineParentData).offset = Offset(
      rtl ? 0 : size.width - m.end.width,
      (size.height - m.end.height) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Tells what stands at the start of a list row the row's [title], so that a
/// screen reader doesn't read the same name twice. Not exported.
class MinimalRowLeading extends InheritedWidget {
  /// Marks [child] as the start of a row titled [title].
  const MinimalRowLeading({
    super.key,
    required this.title,
    required super.child,
  });

  /// The title of the row.
  final Widget title;

  /// Whether [name] is the title of the row around [context].
  static bool repeatsTitle(BuildContext context, String name) {
    final title = minimalSlotText(
      context.getInheritedWidgetOfExactType<MinimalRowLeading>()?.title,
    );
    return title != null &&
        title.trim().toLowerCase() == name.trim().toLowerCase();
  }

  @override
  bool updateShouldNotify(MinimalRowLeading oldWidget) =>
      title != oldWidget.title;
}
