import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';

/// Items in a row or a column with a background behind the selected one, which
/// moves to the next.
class AntGlideRow extends StatefulWidget {
  /// A row of [children] with [piece] behind the one at [index].
  const AntGlideRow({
    super.key,
    required this.index,
    required this.piece,
    required this.children,
    this.direction = Axis.horizontal,
    this.equal = false,
    this.expand = false,
    this.stacks = false,
    this.gap = 0,
    this.fill = 0,
    this.inset = 0,
    this.curve = antEaseInOut,
    this.springs = false,
  });

  /// The index of the selected item; outside the list for none.
  final int index;

  /// The background, as large as the selected item.
  final Widget piece;

  /// The items.
  final List<Widget> children;

  /// Whether they are in a row or in a column.
  final Axis direction;

  /// Whether all items are as wide as the widest.
  final bool equal;

  /// Whether they share the whole width.
  final bool expand;

  /// Whether they are below each other when a row has no space for them.
  final bool stacks;

  /// The space between two items.
  final double gap;

  /// The smallest width of all items together. What is left is shared between
  /// them.
  final double fill;

  /// How much narrower the background is than its item, at each side.
  final double inset;

  /// The curve of the background when it moves.
  final Curve curve;

  /// Whether the background moves like a spring instead of with [curve].
  final bool springs;

  @override
  State<AntGlideRow> createState() => _AntGlideRowState();
}

class _AntGlideRowState extends State<AntGlideRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glide = AnimationController(
    vsync: this,
    duration: antSlow,
    value: 1,
  );
  late final Animation<double> _timed = _glide.drive(
    CurveTween(curve: widget.curve),
  );

  @override
  void didUpdateWidget(AntGlideRow old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    if (RawMotionScope.of(context) == RawMotionMode.full) {
      (context.findRenderObject() as _RenderGlideRow?)?.leave();
      if (widget.springs) {
        _glide.value = 0;
        _glide.animateWith(
          rawSpringSimulation(
            rawSpring(dampingRatio: 0.75, stiffness: 300),
            from: 0,
            to: 1,
          ),
        );
      } else {
        _glide.forward(from: 0);
      }
    } else {
      _glide.value = 1;
    }
  }

  @override
  void dispose() {
    _glide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GlideRow(
    way: widget.springs ? _glide : _timed,
    index: widget.index,
    direction: widget.direction,
    equal: widget.equal,
    expand: widget.expand,
    stacks: widget.stacks,
    gap: widget.gap,
    fill: widget.fill,
    inset: widget.inset,
    textDirection: Directionality.of(context),
    children: [widget.piece, ...widget.children],
  );
}

class _GlideRow extends MultiChildRenderObjectWidget {
  const _GlideRow({
    required this.way,
    required this.index,
    required this.direction,
    required this.equal,
    required this.expand,
    required this.stacks,
    required this.gap,
    required this.fill,
    required this.inset,
    required this.textDirection,
    required super.children,
  });

  final Animation<double> way;
  final int index;
  final Axis direction;
  final bool equal, expand, stacks;
  final double gap, fill, inset;
  final TextDirection textDirection;

  @override
  _RenderGlideRow createRenderObject(BuildContext context) =>
      _RenderGlideRow(way).._set(this);

  @override
  void updateRenderObject(BuildContext context, _RenderGlideRow renderObject) =>
      renderObject._set(this);
}

class _GlideRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderGlideRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GlideRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GlideRowParentData> {
  _RenderGlideRow(this._way);

  final Animation<double> _way;
  int _index = -1;
  Axis _axis = Axis.horizontal;
  bool _equal = false, _expand = false, _stacks = false;
  double _gap = 0, _fill = 0, _inset = 0, _share = 0;
  TextDirection _direction = TextDirection.ltr;
  // Where the piece is, and where it left from.
  Rect? _piece, _from;

  void _set(_GlideRow w) {
    if (w.index == _index &&
        w.direction == _axis &&
        w.equal == _equal &&
        w.expand == _expand &&
        w.stacks == _stacks &&
        w.gap == _gap &&
        w.fill == _fill &&
        w.inset == _inset &&
        w.textDirection == _direction) {
      return;
    }
    _index = w.index;
    _axis = w.direction;
    _equal = w.equal;
    _expand = w.expand;
    _stacks = w.stacks;
    _gap = w.gap;
    _fill = w.fill;
    _inset = w.inset;
    _direction = w.textDirection;
    markNeedsLayout();
  }

  /// Starts the movement from the place where the background is now.
  void leave() => _from = _piece;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _way.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _way.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GlideRowParentData) {
      child.parentData = _GlideRowParentData();
    }
  }

  List<RenderBox> get _items {
    final all = getChildrenAsList();
    return all.sublist(1);
  }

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
      if (!dry) (child.parentData! as _GlideRowParentData).offset = at;
    }

    final most = constraints.maxWidth;
    final gaps = _gaps(items.length);
    final natural = [
      for (final item in items) item.getMaxIntrinsicWidth(double.infinity),
    ];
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
      // Every name on one line where there is room for that, else none less
      // than its longest word.
      final onOneLine = natural.reduce((a, b) => a + b) <= room;
      widths = _shared(room, onOneLine ? natural : _minima(items));
    } else {
      final sum = natural.reduce((a, b) => a + b);
      final share = sum + gaps <= most ? 1.0 : math.max(0, most - gaps) / sum;
      _share = math.max(0, _fill - sum - gaps) / items.length;
      widths = [for (final w in natural) w * share + _share];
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
      x += widths[i] + _gap;
    }
    return Size(whole, height);
  }

  @override
  void performLayout() {
    size = constraints.constrain(_place(constraints, dry: false));
    final piece = firstChild!;
    final items = _items;
    if (_index < 0 || _index >= items.length) {
      _piece = _from = null;
      piece.layout(BoxConstraints.tight(Size.zero));
      return;
    }
    final chosen = items[_index];
    final whole =
        (chosen.parentData! as _GlideRowParentData).offset & chosen.size;
    final to = _axis == Axis.vertical
        ? whole
        : EdgeInsets.symmetric(horizontal: _inset + _share / 2)
              .deflateRect(whole);
    final from = _from;
    final t = _way.value;
    if (t >= 1) _from = null;
    final rect = from == null || t >= 1 ? to : Rect.lerp(from, to, t)!;
    _piece = rect;
    piece.layout(BoxConstraints.tight(rect.size));
    (piece.parentData! as _GlideRowParentData).offset = rect.topLeft;
  }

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
