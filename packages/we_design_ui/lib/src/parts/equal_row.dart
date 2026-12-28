import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'common.dart';

/// Items beside each other with a thin line between two of them, under each
/// other where a row would break a word. Not exported.
class WeEqualRow extends MultiChildRenderObjectWidget {
  /// [children] in a row.
  const WeEqualRow({
    super.key,
    required super.children,
    this.direction = Axis.horizontal,
    this.equal = true,
    this.expand = false,
    this.line,
    this.least = 0,
    this.wide = 0,
  });

  /// Along the page, or down it.
  final Axis direction;

  /// Whether every item is as wide as the widest, as far as no word breaks.
  final bool equal;

  /// Whether they share the whole width.
  final bool expand;

  /// The colour of the lines between them; none when null.
  final Color? line;

  /// How high an item is at least where they stand under each other.
  final double least;

  /// How wide an item is at least where there is room for that.
  final double wide;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEqualRow(this, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEqualRow)._set(this, Directionality.of(context));
}

class _EqualRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEqualRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EqualRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EqualRowParentData> {
  _RenderEqualRow(WeEqualRow w, this._direction)
    : _axis = w.direction,
      _equal = w.equal,
      _expand = w.expand,
      _line = w.line,
      _least = w.least,
      _wide = w.wide;

  Axis _axis;
  bool _equal, _expand;
  Color? _line;
  double _least, _wide;
  TextDirection _direction;
  // Whether the row stands on end for want of room.
  bool _stacked = false;

  void _set(WeEqualRow w, TextDirection direction) {
    if (w.line != _line) {
      _line = w.line;
      markNeedsPaint();
    }
    if (w.direction == _axis &&
        w.equal == _equal &&
        w.expand == _expand &&
        w.least == _least &&
        w.wide == _wide &&
        direction == _direction) {
      return;
    }
    _axis = w.direction;
    _equal = w.equal;
    _expand = w.expand;
    _least = w.least;
    _wide = w.wide;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EqualRowParentData) {
      child.parentData = _EqualRowParentData();
    }
  }

  List<RenderBox> get _items => getChildrenAsList();

  @override
  double computeMinIntrinsicWidth(double height) =>
      _minima(_items).fold(0, math.max);

  @override
  double computeMaxIntrinsicWidth(double height) => _width(_natural);

  double _natural(RenderBox item) =>
      math.max(_wide, item.getMaxIntrinsicWidth(double.infinity));

  double _width(double Function(RenderBox child) of) {
    final widths = [for (final item in _items) of(item)];
    if (widths.isEmpty) return 0;
    final widest = widths.reduce(math.max);
    if (_axis == Axis.vertical) return widest;
    return _equal ? widest * widths.length : widths.reduce((a, b) => a + b);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _place(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(_place(constraints, dry: true));

  // How wide each must be for its longest word.
  static List<double> _minima(List<RenderBox> items) => [
    for (final item in items) item.getMinIntrinsicWidth(double.infinity),
  ];

  // Shares [room] out evenly, but gives none less than its own of [minima].
  static List<double> _shared(double room, List<double> minima) {
    final widths = List.filled(minima.length, 0.0);
    final open = {for (var i = 0; i < minima.length; i++) i};
    var left = room;
    while (open.isNotEmpty) {
      final each = left / open.length;
      final wide = open.where((i) => minima[i] > each).toList();
      if (wide.isEmpty || wide.length == open.length) {
        for (final i in open) {
          widths[i] = math.max(0, each);
        }
        break;
      }
      for (final i in wide) {
        widths[i] = minima[i];
        left -= minima[i];
        open.remove(i);
      }
    }
    return widths;
  }

  // Lays the items out (or measures them) and gives the room they take.
  Size _place(BoxConstraints constraints, {required bool dry}) {
    final items = _items;
    if (items.isEmpty) return Size.zero;
    Size measure(RenderBox child, BoxConstraints box) {
      if (dry) return child.getDryLayout(box);
      child.layout(box, parentUsesSize: true);
      return child.size;
    }

    void put(RenderBox child, Offset at) {
      if (!dry) (child.parentData! as _EqualRowParentData).offset = at;
    }

    final most = constraints.maxWidth;
    final natural = [for (final item in items) _natural(item)];
    // Under each other where a row would break a word.
    final stacked = _minima(items).fold(0.0, (a, b) => a + b) > most;
    if (!dry) _stacked = _axis == Axis.vertical || stacked;
    if (_axis == Axis.vertical || stacked) {
      final width = _expand && constraints.hasBoundedWidth
          ? most
          : math.min(most, natural.reduce(math.max));
      var y = 0.0;
      for (final item in items) {
        put(item, Offset(0, y));
        y += measure(
          item,
          BoxConstraints(minWidth: width, maxWidth: width, minHeight: _least),
        ).height;
      }
      return Size(width, y);
    }

    final List<double> widths;
    if (_equal || _expand) {
      final wanted = natural.reduce(math.max) * items.length;
      final room = _expand
          ? (most.isFinite ? most : math.max(wanted, constraints.minWidth))
          : math.min(wanted, most);
      // Every name on one line where there is room for that, else none less
      // than its longest word.
      final onOneLine = natural.reduce((a, b) => a + b) <= room;
      widths = _shared(room, onOneLine ? natural : _minima(items));
    } else {
      final sum = natural.reduce((a, b) => a + b);
      final share = sum <= most ? 1.0 : math.max(0, most) / sum;
      widths = [for (final w in natural) w * share];
    }
    // As tall as the tallest, each as tall as the row.
    var height = constraints.minHeight;
    for (final (i, item) in items.indexed) {
      height = math.max(height, item.getMaxIntrinsicHeight(widths[i]));
    }
    final whole = widths.reduce((a, b) => a + b);
    var x = 0.0;
    for (final (i, item) in items.indexed) {
      final left = _direction == TextDirection.ltr ? x : whole - x - widths[i];
      measure(item, BoxConstraints.tightFor(width: widths[i], height: height));
      put(item, Offset(left, 0));
      x += widths[i];
    }
    return Size(whole, height);
  }

  @override
  void performLayout() =>
      size = constraints.constrain(_place(constraints, dry: false));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
    final line = _line;
    if (line == null) return;
    final paint = Paint()..color = line;
    for (final item in _items.skip(1)) {
      final at = (item.parentData! as _EqualRowParentData).offset + offset;
      final x = _direction == TextDirection.ltr
          ? at.dx
          : at.dx + item.size.width - weLine;
      context.canvas.drawRect(
        _stacked
            ? Rect.fromLTWH(at.dx, at.dy, size.width, weLine)
            : Rect.fromLTWH(x, at.dy, weLine, size.height),
        paint,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
