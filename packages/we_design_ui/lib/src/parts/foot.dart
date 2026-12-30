import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'equal_row.dart';

/// The buttons at the bottom of a sheet; null when there are none.
Widget? weFoot(List<Widget> actions, {double top = 24, double bottom = 0}) =>
    actions.isEmpty
    ? null
    : Padding(
        padding: EdgeInsets.only(top: top, bottom: bottom),
        child: OverflowBar(
          alignment: MainAxisAlignment.center,
          overflowAlignment: OverflowBarAlignment.center,
          overflowDirection: VerticalDirection.up,
          spacing: 16,
          overflowSpacing: 16,
          children: [
            for (final action in actions)
              actions.length > 1
                  ? WeFootScope(cells: false, child: action)
                  : action,
          ],
        ),
      );

/// Two buttons that share the width, or are below each other when a word
/// doesn't fit.
Widget weFootAcross(Widget first, Widget second) => WeEqualRow(
  expand: true,
  children: [
    for (final (button, sides) in [
      (first, const EdgeInsetsDirectional.fromSTEB(0, 4, 8, 4)),
      (second, const EdgeInsetsDirectional.fromSTEB(8, 4, 0, 4)),
    ])
      Padding(
        padding: sides,
        child: WeFootScope(cells: false, child: button),
      ),
  ],
);

/// Tells a [WeButton] that it is at the bottom of a dialog, where it is a cell,
/// or beside another one in a sheet, where it is narrower.
class WeFootScope extends InheritedWidget {
  /// Tells the buttons in [child].
  const WeFootScope({super.key, required this.cells, required super.child});

  /// Whether the buttons are cells.
  final bool cells;

  /// The one around [context]; null for none.
  static WeFootScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WeFootScope>();

  @override
  bool updateShouldNotify(WeFootScope old) => cells != old.cells;
}

/// The buttons at the bottom of a dialog; null when there are none.
Widget? weCells(BuildContext context, List<Widget> actions) => actions.isEmpty
    ? null
    : _Cells(
        line: WeTheme.of(context).colors.line,
        direction: Directionality.of(context),
        children: [
          for (final action in actions) WeFootScope(cells: true, child: action),
        ],
      );

class _Cells extends MultiChildRenderObjectWidget {
  const _Cells({
    required this.line,
    required this.direction,
    required super.children,
  });

  final Color line;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCells(line, direction);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderCells)
        ..line = line
        ..direction = direction;
}

class _CellData extends ContainerBoxParentData<RenderBox> {}

class _RenderCells extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CellData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CellData> {
  _RenderCells(this._line, this._direction);

  Color _line;
  set line(Color value) {
    if (value == _line) return;
    _line = value;
    markNeedsPaint();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  bool _stacked = false;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CellData) child.parentData = _CellData();
  }

  bool _stacks(double width) {
    final each = width / childCount;
    for (var cell = firstChild; cell != null; cell = childAfter(cell)) {
      if (cell.getMaxIntrinsicWidth(double.infinity) > each) return true;
    }
    return false;
  }

  Size _lay(
    BoxConstraints constraints,
    Size Function(RenderBox cell, BoxConstraints room) lay,
  ) {
    final width = constraints.maxWidth;
    final each = _stacks(width) ? width : width / childCount;
    var tallest = 0.0, all = 0.0;
    for (var cell = firstChild; cell != null; cell = childAfter(cell)) {
      final size = lay(cell, BoxConstraints.tightFor(width: each));
      tallest = math.max(tallest, size.height);
      all += size.height;
    }
    return constraints.constrain(Size(width, each == width ? all : tallest));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, (cell, room) => cell.getDryLayout(room));

  @override
  void performLayout() {
    size = _lay(constraints, (cell, room) {
      cell.layout(room, parentUsesSize: true);
      return cell.size;
    });
    _stacked = childCount == 1 || _stacks(size.width);
    if (_stacked) {
      // The main one, the last, stands on top.
      var top = 0.0;
      for (var cell = lastChild; cell != null; cell = childBefore(cell)) {
        (cell.parentData! as _CellData).offset = Offset(0, top);
        top += cell.size.height;
      }
      return;
    }
    final each = size.width / childCount;
    var i = 0;
    for (var cell = firstChild; cell != null; cell = childAfter(cell)) {
      final room = BoxConstraints.tight(Size(each, size.height));
      if (cell.size.height != size.height) {
        cell.layout(room, parentUsesSize: true);
      }
      final at = _direction == TextDirection.ltr ? i : childCount - 1 - i;
      (cell.parentData! as _CellData).offset = Offset(each * at, 0);
      i++;
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _widest((cell) => cell.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      childCount *
      _widest((cell) => cell.getMaxIntrinsicWidth(double.infinity));

  double _widest(double Function(RenderBox cell) of) {
    var widest = 0.0;
    for (var cell = firstChild; cell != null; cell = childAfter(cell)) {
      widest = math.max(widest, of(cell));
    }
    return widest;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _lay(
    BoxConstraints(maxWidth: width),
    (cell, room) =>
        Size(room.maxWidth, cell.getMaxIntrinsicHeight(room.maxWidth)),
  ).height;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
    final paint = Paint()..color = _line;
    context.canvas.drawRect(offset & Size(size.width, weLine), paint);
    for (var cell = firstChild; cell != null; cell = childAfter(cell)) {
      final at = (cell.parentData! as _CellData).offset;
      if (at == Offset.zero) continue;
      context.canvas.drawRect(
        (offset + at) &
            (_stacked ? Size(size.width, weLine) : Size(weLine, size.height)),
        paint,
      );
    }
  }
}
