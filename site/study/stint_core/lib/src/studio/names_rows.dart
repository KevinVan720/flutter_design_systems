import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lines of three names, all set the same way: in three columns where each word
/// has its room in its own, else the second and the third under the first. Were
/// the window to decide, a narrow card on a wide page would break words in two.
class NamesRows extends MultiChildRenderObjectWidget {
  NamesRows({
    super.key,
    required List<(Widget name, Widget second, Widget third)> lines,
    Widget? rule,
    this.columns = true,
    this.gap = 0,
    this.underSpacing = 0,
    this.beside = 0,
    this.between = 0,
  }) : ruled = rule != null,
       super(
         children: [
           for (final (i, (name, second, third)) in lines.indexed) ...[
             if (i > 0) ?rule,
             name,
             second,
             third,
           ],
         ],
       );

  /// Whether a rule stands between two lines.
  final bool ruled;

  /// Whether they may stand in columns at all.
  final bool columns;

  /// The space between two columns.
  final double gap;

  /// The space between a name and what stands under it, and between the two
  /// there.
  final double underSpacing, beside;

  /// The space between two lines, and between a line and the rule.
  final double between;

  @override
  RenderNamesRows createRenderObject(BuildContext context) =>
      RenderNamesRows().._set(this, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderNamesRows renderObject) =>
      renderObject._set(this, Directionality.of(context));
}

/// A child of [NamesRows].
class _NameParentData extends ContainerBoxParentData<RenderBox> {}

/// The lines of [NamesRows].
class RenderNamesRows extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _NameParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _NameParentData> {
  // What each column has of a line's width.
  static const _shares = [4, 5, 5];

  bool _ruled = false, _columns = true;
  double _gap = 0, _underSpacing = 0, _beside = 0, _between = 0;
  TextDirection _direction = TextDirection.ltr;

  void _set(NamesRows to, TextDirection direction) {
    if ((
          to.ruled,
          to.columns,
          to.gap,
          to.underSpacing,
          to.beside,
          to.between,
          direction,
        ) ==
        (
          _ruled,
          _columns,
          _gap,
          _underSpacing,
          _beside,
          _between,
          _direction,
        )) {
      return;
    }
    _ruled = to.ruled;
    _columns = to.columns;
    _gap = to.gap;
    _underSpacing = to.underSpacing;
    _beside = to.beside;
    _between = to.between;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _NameParentData) {
      child.parentData = _NameParentData();
    }
  }

  // The lines, each after the first with the rule over it.
  List<({RenderBox? rule, List<RenderBox> names})> get _lines {
    final all = getChildrenAsList(),
        lines = <({RenderBox? rule, List<RenderBox> names})>[];
    for (var i = 0; i < all.length; i += 3) {
      final rule = _ruled && i > 0 ? all[i++] : null;
      lines.add((rule: rule, names: all.sublist(i, i + 3)));
    }
    return lines;
  }

  double _column(double width, int i) =>
      math.max(0, width - 2 * _gap) / 14 * _shares[i];

  Size _arrange(
    BoxConstraints constraints,
    ChildLayouter layout, [
    void Function(RenderBox child, Offset at)? place,
  ]) {
    final lines = _lines, most = constraints.maxWidth;
    final inColumns =
        _columns &&
        most.isFinite &&
        lines.every(
          (line) => line.names.indexed.every(
            (name) =>
                name.$2.getMinIntrinsicWidth(double.infinity) <=
                _column(most, name.$1) + .01,
          ),
        );
    final loose = BoxConstraints(maxWidth: most);
    final placed = <(RenderBox, Offset, Size)>[];
    var y = 0.0;
    for (final (i, line) in lines.indexed) {
      if (i > 0) {
        y += _between;
        if (line.rule case final rule?) {
          final size = layout(rule, loose);
          placed.add((rule, Offset(0, y), size));
          y += size.height;
        }
        y += _between;
      }
      if (inColumns) {
        final sizes = [
          for (final (i, name) in line.names.indexed)
            layout(name, BoxConstraints.tightFor(width: _column(most, i))),
        ];
        final height = sizes.map((size) => size.height).reduce(math.max);
        var x = 0.0;
        for (final (i, name) in line.names.indexed) {
          placed.add((
            name,
            Offset(x, y + (height - sizes[i].height) / 2),
            sizes[i],
          ));
          x += sizes[i].width + _gap;
        }
        y += height;
      } else {
        final [name, second, third] = line.names;
        final [first, one, other] = [
          for (final name in line.names) layout(name, loose),
        ];
        placed.add((name, Offset(0, y), first));
        y += first.height + _underSpacing;
        placed.add((second, Offset(0, y), one));
        if (one.width + _beside + other.width <= most) {
          placed.add((third, Offset(one.width + _beside, y), other));
          y += math.max(one.height, other.height);
        } else {
          y += one.height;
          placed.add((third, Offset(0, y), other));
          y += other.height;
        }
      }
    }
    final width = inColumns
        ? most
        : placed.fold(0.0, (width, child) {
            final (_, at, size) = child;
            return math.max(width, at.dx + size.width);
          });
    if (place != null) {
      for (final (child, at, size) in placed) {
        place(child, switch (_direction) {
          TextDirection.ltr => at,
          TextDirection.rtl => Offset(width - at.dx - size.width, at.dy),
        });
      }
    }
    return constraints.constrain(Size(width, y));
  }

  @override
  void performLayout() => size = _arrange(
    constraints,
    ChildLayoutHelper.layoutChild,
    (child, at) => (child.parentData! as _NameParentData).offset = at,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  double computeMinIntrinsicWidth(double height) => _lines
      .expand((line) => line.names)
      .fold(
        0,
        (most, name) =>
            math.max(most, name.getMinIntrinsicWidth(double.infinity)),
      );

  @override
  double computeMaxIntrinsicWidth(double height) {
    var most = 0.0;
    for (final line in _lines) {
      final [name, second, third] = [
        for (final name in line.names)
          name.getMaxIntrinsicWidth(double.infinity),
      ];
      most = math.max(
        most,
        _columns
            // Each column so wide that its name keeps to one line.
            ? [
                    for (final (i, wide) in [name, second, third].indexed)
                      wide * 14 / _shares[i],
                  ].reduce(math.max) +
                  2 * _gap
            : math.max(name, second + _beside + third),
      );
    }
    return most;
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
