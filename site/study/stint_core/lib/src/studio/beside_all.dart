import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lines that begin with a name and end in a control, all set the same way: each
/// control beside its words where every name then has one or two lines, else each
/// under its words. Were each line to decide for itself, one control would stand
/// beside its words and the next one under them.
class BesideAll extends MultiChildRenderObjectWidget {
  BesideAll({
    super.key,
    required List<(Widget words, Widget end)> lines,
    Widget? rule,
    this.spacing = 0,
    this.underSpacing = 0,
    this.between = 0,
  }) : ruled = rule != null,
       super(
         children: [
           for (final (i, (words, end)) in lines.indexed) ...[
             if (i > 0) ?rule,
             words,
             end,
           ],
         ],
       );

  /// Whether a rule stands between two lines.
  final bool ruled;

  /// The space between the words and a control beside them, and under them.
  final double spacing, underSpacing;

  /// The space between two lines, and between a line and the rule.
  final double between;

  @override
  RenderBesideAll createRenderObject(BuildContext context) => RenderBesideAll()
    .._set(ruled, spacing, underSpacing, between, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderBesideAll renderObject) =>
      renderObject._set(
        ruled,
        spacing,
        underSpacing,
        between,
        Directionality.of(context),
      );
}

/// A child of [BesideAll].
class _LineParentData extends ContainerBoxParentData<RenderBox> {}

/// The lines of [BesideAll].
class RenderBesideAll extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _LineParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _LineParentData> {
  bool _ruled = false;
  double _spacing = 0, _underSpacing = 0, _between = 0;
  TextDirection _direction = TextDirection.ltr;

  void _set(
    bool ruled,
    double spacing,
    double underSpacing,
    double between,
    TextDirection direction,
  ) {
    if ((ruled, spacing, underSpacing, between, direction) ==
        (_ruled, _spacing, _underSpacing, _between, _direction)) {
      return;
    }
    _ruled = ruled;
    _spacing = spacing;
    _underSpacing = underSpacing;
    _between = between;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _LineParentData) {
      child.parentData = _LineParentData();
    }
  }

  // The lines, each after the first with the rule over it.
  List<({RenderBox? rule, RenderBox words, RenderBox end})> get _lines {
    final all = getChildrenAsList();
    return [
      for (var i = 0; i < all.length; i += 2)
        if (_ruled && i > 0)
          (rule: all[i++], words: all[i], end: all[i + 1])
        else
          (rule: null, words: all[i], end: all[i + 1]),
    ];
  }

  // Whether the words keep whole in [room]: the name on two lines at most, what
  // stands under it on one.
  static bool _fits(RenderBox words, double room) {
    var name = true, fits = true;
    void look(RenderObject box) {
      if (box is! RenderParagraph) return box.visitChildren(look);
      final longest = box.getMinIntrinsicWidth(double.infinity);
      final most = box.getMaxIntrinsicWidth(double.infinity);
      fits =
          fits &&
          longest <= room + .01 &&
          (most <= room + .01 ||
              name &&
                  box.getDryLayout(BoxConstraints(maxWidth: room)).height <
                      box.getDryLayout(const BoxConstraints()).height * 2.5);
      name = false;
    }

    look(words);
    return fits;
  }

  Size _arrange(
    BoxConstraints constraints,
    ChildLayouter layout, [
    void Function(RenderBox child, Offset at)? place,
  ]) {
    final lines = _lines;
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final ends = [for (final line in lines) layout(line.end, loose)];
    final widest = ends.fold(0.0, (most, end) => math.max(most, end.width));
    // Where there is no limit, as wide as the longest line.
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : getMaxIntrinsicWidth(double.infinity);
    final room = width - _spacing - widest;
    final beside = room > 0 && lines.every((line) => _fits(line.words, room));
    double start(double left, double wide) => switch (_direction) {
      TextDirection.ltr => left,
      TextDirection.rtl => width - left - wide,
    };
    var y = 0.0;
    for (final (i, line) in lines.indexed) {
      if (i > 0) y += _between;
      if (line.rule case final rule?) {
        final size = layout(rule, BoxConstraints.tightFor(width: width));
        place?.call(rule, Offset(0, y));
        y += size.height + _between;
      }
      final words = layout(
        line.words,
        BoxConstraints(maxWidth: beside ? room : width),
      );
      final end = ends[i];
      if (beside) {
        final height = math.max(words.height, end.height);
        place?.call(
          line.words,
          Offset(start(0, words.width), y + (height - words.height) / 2),
        );
        place?.call(
          line.end,
          Offset(
            start(width - end.width, end.width),
            y + (height - end.height) / 2,
          ),
        );
        y += height;
      } else {
        place?.call(line.words, Offset(start(0, words.width), y));
        y += words.height + _underSpacing;
        place?.call(line.end, Offset(start(0, end.width), y));
        y += end.height;
      }
    }
    return constraints.constrain(Size(width, y));
  }

  @override
  void performLayout() => size = _arrange(
    constraints,
    ChildLayoutHelper.layoutChild,
    (child, at) => (child.parentData! as _LineParentData).offset = at,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  double computeMinIntrinsicWidth(double height) => _lines.fold(
    0,
    (most, line) => [
      most,
      line.words.getMinIntrinsicWidth(double.infinity),
      line.end.getMinIntrinsicWidth(double.infinity),
    ].reduce(math.max),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    var words = 0.0, end = 0.0;
    for (final line in _lines) {
      words = math.max(words, line.words.getMaxIntrinsicWidth(double.infinity));
      end = math.max(end, line.end.getMaxIntrinsicWidth(double.infinity));
    }
    return words + _spacing + end;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
