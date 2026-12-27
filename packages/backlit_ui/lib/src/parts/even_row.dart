import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Items in a row (or a column), as wide as their words or as each other. Not
/// exported.
class BacklitEvenRow extends MultiChildRenderObjectWidget {
  /// [children] in a row, or down the page.
  const BacklitEvenRow({
    super.key,
    this.direction = Axis.horizontal,
    this.equal = false,
    this.expand = false,
    this.stacks = false,
    this.gap = 0,
    required super.children,
  });

  /// Along the page, or down it.
  final Axis direction;

  /// Whether every item is as wide as the widest, as far as each keeps its
  /// words on one line, or at least no word breaks.
  final bool equal;

  /// Whether they share the whole width.
  final bool expand;

  /// Whether they stand under each other where a row would break a word.
  final bool stacks;

  /// The room between two items.
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEvenRow().._set(this, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEvenRow)._set(this, Directionality.of(context));
}

class _EvenRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEvenRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EvenRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EvenRowParentData> {
  Axis _axis = Axis.horizontal;
  bool _equal = false, _expand = false, _stacks = false;
  double _gap = 0;
  TextDirection _direction = TextDirection.ltr;

  void _set(BacklitEvenRow row, TextDirection direction) {
    if (row.direction == _axis &&
        row.equal == _equal &&
        row.expand == _expand &&
        row.stacks == _stacks &&
        row.gap == _gap &&
        direction == _direction) {
      return;
    }
    _axis = row.direction;
    _equal = row.equal;
    _expand = row.expand;
    _stacks = row.stacks;
    _gap = row.gap;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EvenRowParentData) {
      child.parentData = _EvenRowParentData();
    }
  }

  List<RenderBox> get _items => getChildrenAsList();

  double _gaps(int count) => _gap * math.max(0, count - 1);

  @override
  double computeMinIntrinsicWidth(double height) => _stacks
      ? _minima(_items).fold(0, math.max)
      : _width((c) => c.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _width((c) => c.getMaxIntrinsicWidth(double.infinity));

  double _width(double Function(RenderBox child) of) {
    final widths = [for (final item in _items) of(item)];
    if (widths.isEmpty) return 0;
    final widest = widths.reduce(math.max);
    if (_axis == Axis.vertical) return widest;
    final sum = _equal
        ? widest * widths.length
        : widths.reduce((a, b) => a + b);
    return sum + _gaps(widths.length);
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

  // Shares [room] out evenly, but gives none less than it needs.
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
      if (!dry) (child.parentData! as _EvenRowParentData).offset = at;
    }

    final most = constraints.maxWidth;
    final natural = [
      for (final item in items) item.getMaxIntrinsicWidth(double.infinity),
    ];
    var gaps = _gaps(items.length);
    if (_expand && most.isFinite) {
      // The gaps close before a name goes on a second line.
      final spare = most - natural.reduce((a, b) => a + b);
      if (spare >= 0) gaps = math.min(gaps, spare);
    }
    final gap = items.length > 1 ? gaps / (items.length - 1) : 0.0;
    final stacked =
        _stacks && _minima(items).fold(0.0, (a, b) => a + b) + gaps > most;
    if (_axis == Axis.vertical || stacked) {
      final width = _expand && constraints.hasBoundedWidth
          ? most
          : math.min(most, natural.reduce(math.max));
      var y = 0.0;
      for (final item in items) {
        if (y > 0) y += _gap;
        put(item, Offset(0, y));
        y += measure(item, BoxConstraints.tightFor(width: width)).height;
      }
      return Size(width, y);
    }

    final List<double> widths;
    if (_equal || _expand) {
      final wanted = natural.reduce(math.max) * items.length;
      final room = _expand && most.isFinite
          ? most - gaps
          : math.min(wanted, most - gaps);
      // A hair of room, for what adding and taking away leaves over.
      final onOneLine = natural.reduce((a, b) => a + b) <= room + 0.01;
      widths = _shared(room, onOneLine ? natural : _minima(items));
    } else {
      final sum = natural.reduce((a, b) => a + b);
      final share = sum + gaps <= most ? 1.0 : math.max(0, most - gaps) / sum;
      widths = [for (final w in natural) w * share];
    }
    // As tall as the tallest, each as tall as the row.
    var height = constraints.minHeight;
    for (final (i, item) in items.indexed) {
      height = math.max(height, item.getMaxIntrinsicHeight(widths[i]));
    }
    final whole = widths.reduce((a, b) => a + b) + gaps;
    var x = 0.0;
    for (final (i, item) in items.indexed) {
      final left = _direction == TextDirection.ltr ? x : whole - x - widths[i];
      measure(item, BoxConstraints.tightFor(width: widths[i], height: height));
      put(item, Offset(left, 0));
      x += widths[i] + gap;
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
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
