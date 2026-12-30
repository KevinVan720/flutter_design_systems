/// The start, the end and the line of a list row.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Marks what is at the end of a list row, so that it drops its own padding
/// there.
class Fluent2InRow extends InheritedWidget {
  /// Marks [child] as the end of a row.
  const Fluent2InRow({required super.child, super.key});

  /// Whether [context] is at the end of a row.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2InRow>() != null;

  @override
  bool updateShouldNotify(Fluent2InRow oldWidget) => false;
}

/// A title with something at its end on one line. What is at the end takes at
/// most [endShare] of the line, the title the rest.
class Fluent2RowLine extends MultiChildRenderObjectWidget {
  /// [title], then [end], [gap] apart.
  Fluent2RowLine({
    super.key,
    required Widget title,
    required Widget end,
    required this.gap,
    this.endShare = 2 / 3,
  }) : super(children: [title, end]);

  /// The space between the two.
  final double gap;

  /// The largest share of the line that the end takes, 0 to 1.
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('gap', gap))
      ..add(DoubleProperty('endShare', endShare));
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

  /// The largest width of the end on a line [width] wide.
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

/// Marks what is at the start of a list row, so that an avatar with the same
/// name as the row's [title] isn't read out twice.
class Fluent2RowLeading extends InheritedWidget {
  /// Marks [child] as the start of a row with [title].
  const Fluent2RowLeading({
    required this.title,
    required super.child,
    super.key,
  });

  /// The row's title.
  final String title;

  /// Whether [name] only repeats the title of the row around [context].
  static bool repeatsTitle(BuildContext context, String name) {
    final title = context
        .getInheritedWidgetOfExactType<Fluent2RowLeading>()
        ?.title;
    return title != null &&
        name.trim().isNotEmpty &&
        title.trim().toLowerCase() == name.trim().toLowerCase();
  }

  @override
  bool updateShouldNotify(Fluent2RowLeading oldWidget) =>
      title != oldWidget.title;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('title', title));
  }
}
