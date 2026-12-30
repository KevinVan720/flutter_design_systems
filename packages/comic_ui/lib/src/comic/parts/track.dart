// One trough for every row of choices Comic draws (segmented buttons, tabs, the pager and the stepper): a single rim
// around cells that stand side by side with no dividers, and, where one cell is chosen, a floating thumb. The thumb is
// the trough's own outline moved in by the rim and one gap on every side (concentric: each corner is the trough's
// less that inset, floored at zero; a capsule's thumb is a capsule), and it slides from cell to cell on the motion
// tokens. Cells take one width, so no choice reads larger than another, and a cell's words never move when it is
// chosen: only their ink changes.
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawReduceMotionOf;

import '../press.dart';
import '../styled.dart';
import '../theme.dart';
import '../knobs.dart' show ComicSpace;
import 'pop.dart';

/// The bar of a control with several cells side by side, such as a
/// [ComicSegmentedButton], with a thumb under the selected one.
///
/// With [equal] all cells have the same width. Without it each has its own, and
/// those in [grow] share what is left.
class ComicTrack extends StatelessWidget {
  /// A bar with [cells].
  const ComicTrack({
    super.key,
    required this.shape,
    required this.side,
    required this.fill,
    required this.cells,
    this.thumb,
    this.selectedIndex,
    this.gap = ComicTrack.inset,
    this.equal = true,
    this.stackWhenNarrow = false,
    this.expand = false,
    this.cellWidth,
    this.grow = const {},
    this.minHeight,
  });

  /// The space between the thumb and the outline of the bar.
  static const double inset = 2;

  /// The shape of the bar.
  final OutlinedBorder shape;

  /// The outline of the bar.
  final BorderSide side;

  /// The background of the bar.
  final Color fill;

  /// The colour of the thumb.
  final Color? thumb;

  /// The index of the selected cell; null for none.
  final int? selectedIndex;

  /// The space between the outline of the bar and the background of a cell.
  final double gap;

  /// Whether all cells have the same width.
  final bool equal;

  /// Whether the cells go below each other when their labels don't fit side by
  /// side.
  final bool stackWhenNarrow;

  /// Whether the bar fills the width it can have.
  final bool expand;

  /// The width of a cell where the width has no limit; that of the widest cell
  /// when null.
  final double? cellWidth;

  /// The indexes of the cells that share the width left over, when [equal] is
  /// false.
  final Set<int> grow;

  /// The least height; that of a field when null.
  final double? minHeight;

  /// The cells, in order.
  final List<Widget> cells;

  /// The shape of a cell's background in a bar with [shape].
  static OutlinedBorder cellShape(
    OutlinedBorder shape,
    BorderSide rim, [
    double gap = inset,
  ]) => comicInsetShape(shape, rim.width + gap);

  /// Whether the thumb is under the cell at [index], for the colour of its
  /// label.
  static bool hasThumb(BuildContext context, int index) =>
      context.dependOnInheritedWidgetOfExactType<_ThumbPlace>()?.index == index;

  /// The height of a field at [context], with the user's text size.
  static double fieldHeight(BuildContext context) {
    final t = ComicTheme.of(context);
    return math.max(
      math.max(comicTargetOf(context), t.density.height(48)),
      comicOneLineHeight(
        context,
        comicFieldText(t),
        t.borderWidth(2.5),
        capHeight: t.typeface.text.capHeight ?? .7,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inner = cellShape(shape, side, gap);
    final still = rawReduceMotionOf(context);
    final motion = ComicMotion.of(context);
    final height = minHeight ?? fieldHeight(context);
    final selected = selectedIndex;
    return ComicTrough(
      shape: shape,
      side: side,
      fill: fill,
      thumb: thumb,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: selected?.toDouble() ?? -1),
        duration: still || selected == null ? Duration.zero : motion.state,
        curve: motion.standard,
        builder: (context, at, _) => _ThumbPlace(
          index: selected == null ? null : at.round(),
          child: _Cells(
            thumbAt: selected == null ? null : at,
            thumbShape: inner,
            thumb: thumb,
            gap: gap,
            equal: equal,
            stackWhenNarrow: stackWhenNarrow,
            expand: expand,
            cellWidth: cellWidth == null
                ? null
                : math.max(0, cellWidth! - 2 * side.width / cells.length),
            grow: grow,
            height: math.max(0, height),
            rim: side.width,
            direction: Directionality.of(context),
            children: cells,
          ),
        ),
      ),
    );
  }
}

/// Tells the cells which of them the thumb is under.
class _ThumbPlace extends InheritedWidget {
  const _ThumbPlace({required this.index, required super.child});

  final int? index;

  @override
  bool updateShouldNotify(_ThumbPlace old) => index != old.index;
}

/// The background and the outline of a bar around [child], for cells that
/// another widget puts in place.
class ComicTrough extends StatelessWidget {
  /// A bar around [child].
  const ComicTrough({
    super.key,
    required this.shape,
    required this.side,
    required this.fill,
    required this.child,
    this.clip = false,
    this.thumb,
  });

  /// The background of the selected cell.
  final Color? thumb;

  /// The shape of the bar.
  final OutlinedBorder shape;

  /// The outline of the bar.
  final BorderSide side;

  /// The background of the bar.
  final Color fill;

  /// Whether [child] is cut off at [shape].
  final bool clip;

  /// The cells.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Widget cells = Padding(
      padding: EdgeInsets.symmetric(horizontal: side.width),
      child: child,
    );
    return _TrackRim(
      rim: side.width,
      fill: fill,
      thumb: thumb,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: fill, shape: shape),
          child: clip
              ? ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: shape,
                    textDirection: Directionality.of(context),
                  ),
                  child: cells,
                )
              : cells,
        ),
      ),
    );
  }
}

/// Tells the cells the width of the bar's outline.
class _TrackRim extends InheritedWidget {
  const _TrackRim({
    required this.rim,
    required super.child,
    this.fill,
    this.thumb,
  });

  final double rim;

  /// The colours of the bar and of the thumb.
  final Color? fill, thumb;

  static _TrackRim? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TrackRim>();

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TrackRim>()?.rim ?? 0;

  @override
  bool updateShouldNotify(_TrackRim old) =>
      rim != old.rim || fill != old.fill || thumb != old.thumb;
}

/// A cell of a [ComicTrack]. A label that is too wide gets smaller, unless it
/// can [wrap].
class ComicTrackCell extends StatelessWidget {
  /// A cell with [child].
  const ComicTrackCell({
    super.key,
    required this.states,
    required this.shape,
    required this.child,
    this.gap = ComicTrack.inset,
    this.padding = const EdgeInsets.symmetric(horizontal: ComicSpace.gap),
    this.wrap = false,
    this.leastPadding,
    this.overlay,
    this.fill,
    this.side,
  });

  /// The least space beside the label, for when there is too little for
  /// [padding]; null always keeps [padding].
  final double? leastPadding;

  /// The colour over the background in the current states.
  final Color? overlay;

  /// The background, for a group where several cells can be on.
  final Color? fill;

  /// The outline.
  final BorderSide? side;

  /// The current states.
  final Set<WidgetState> states;

  /// The shape.
  final OutlinedBorder shape;

  /// The content.
  final Widget child;

  /// The space between the outline of the bar and the cell.
  final double gap;

  /// Whether the label can have more than one line.
  final bool wrap;

  /// The space around the label.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final track = _TrackRim._of(context);
    final ground =
        fill ??
        (states.contains(WidgetState.selected) ? track?.thumb : null) ??
        track?.fill;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: gap,
        vertical: gap + _TrackRim.of(context),
      ),
      child: ComicStateDecoration(
        decoration: fill == null && side == null
            ? const BoxDecoration()
            : ShapeDecoration(
                color: fill,
                shape: side == null ? shape : shape.copyWith(side: side),
              ),
        // Cells stand side by side inside the rim, so the keyboard's cell pops inside itself, as a row does.
        child: ComicPopInside(
          child: ComicHighlight(
            states: states,
            shape: shape,
            overlay: overlay,
            ringGap: ground,
            child: _GivingPadding(
              padding: padding.resolve(Directionality.of(context)),
              least: leastPadding,
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: wrap
                    ? child
                    : FittedBox(fit: BoxFit.scaleDown, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A face's room round its words: [padding] while the face is wide enough, and where [least] is set, the side room
// gives alike down to [least] a side before the words have less than their whole width. Its min intrinsic width is
// the words' whole width and that least room; its max, the words and [padding].
class _GivingPadding extends SingleChildRenderObjectWidget {
  const _GivingPadding({
    required this.padding,
    required this.least,
    required super.child,
  });

  final EdgeInsets padding;
  final double? least;

  @override
  _RenderGivingPadding createRenderObject(BuildContext context) =>
      _RenderGivingPadding(padding, least);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderGivingPadding renderObject,
  ) {
    renderObject
      ..padding = padding
      ..least = least;
  }
}

class _RenderGivingPadding extends RenderShiftedBox {
  _RenderGivingPadding(this._padding, this._least) : super(null);

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  double? _least;
  set least(double? value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  // Each side's least room.
  double get _leastLeft =>
      _least == null ? _padding.left : math.min(_padding.left, _least!);
  double get _leastRight =>
      _least == null ? _padding.right : math.min(_padding.right, _least!);

  // The room left and right of the words in a face [width] wide.
  (double, double) _sides(double width) {
    final full = _padding.horizontal, floor = _leastLeft + _leastRight;
    if (_least == null || !width.isFinite || full <= floor) {
      return (_padding.left, _padding.right);
    }
    final words = child?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    final sides = (width - words).clamp(floor, full);
    final t = (full - sides) / (full - floor);
    return (
      _padding.left - (_padding.left - _leastLeft) * t,
      _padding.right - (_padding.right - _leastRight) * t,
    );
  }

  BoxConstraints _inner(BoxConstraints constraints) {
    final (left, right) = _sides(constraints.maxWidth);
    return constraints.deflate(
      EdgeInsets.fromLTRB(left, _padding.top, right, _padding.bottom),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final h = math.max(0.0, height - _padding.vertical);
    if (_least == null) {
      return (child?.getMinIntrinsicWidth(h) ?? 0) + _padding.horizontal;
    }
    return (child?.getMaxIntrinsicWidth(h) ?? 0) + _leastLeft + _leastRight;
  }

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(math.max(0.0, height - _padding.vertical)) ??
          0) +
      _padding.horizontal;

  @override
  double computeMinIntrinsicHeight(double width) {
    final (left, right) = _sides(width);
    return (child?.getMinIntrinsicHeight(math.max(0.0, width - left - right)) ??
            0) +
        _padding.vertical;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final (left, right) = _sides(width);
    return (child?.getMaxIntrinsicHeight(math.max(0.0, width - left - right)) ??
            0) +
        _padding.vertical;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (left, right) = _sides(constraints.maxWidth);
    final inner = child?.getDryLayout(_inner(constraints)) ?? Size.zero;
    return constraints.constrain(
      Size(inner.width + left + right, inner.height + _padding.vertical),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final result = child?.getDryBaseline(_inner(constraints), baseline);
    return result == null ? null : result + _padding.top;
  }

  @override
  void performLayout() {
    final child = this.child;
    final (left, right) = _sides(constraints.maxWidth);
    if (child == null) {
      size = constraints.constrain(Size(left + right, _padding.vertical));
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(left, _padding.top);
    size = constraints.constrain(
      Size(
        child.size.width + left + right,
        child.size.height + _padding.vertical,
      ),
    );
  }
}

class _Cells extends MultiChildRenderObjectWidget {
  const _Cells({
    required this.thumbAt,
    required this.thumbShape,
    required this.thumb,
    required this.gap,
    required this.equal,
    required this.stackWhenNarrow,
    required this.expand,
    required this.cellWidth,
    required this.grow,
    required this.height,
    required this.rim,
    required this.direction,
    required super.children,
  });

  final double? thumbAt;
  final OutlinedBorder thumbShape;
  final Color? thumb;
  final double gap;
  final bool equal;
  final bool stackWhenNarrow;
  final bool expand;
  final double? cellWidth;
  final Set<int> grow;
  final double height;
  final double rim;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCells()
    ..thumbAt = thumbAt
    ..thumbShape = thumbShape
    ..thumb = thumb
    ..gap = gap
    ..equal = equal
    ..stackWhenNarrow = stackWhenNarrow
    ..expand = expand
    ..cellWidth = cellWidth
    ..grow = grow
    ..least = height
    ..rim = rim
    ..direction = direction;

  @override
  void updateRenderObject(BuildContext context, _RenderCells cells) => cells
    ..thumbAt = thumbAt
    ..thumbShape = thumbShape
    ..thumb = thumb
    ..gap = gap
    ..equal = equal
    ..stackWhenNarrow = stackWhenNarrow
    ..expand = expand
    ..cellWidth = cellWidth
    ..grow = grow
    ..least = height
    ..rim = rim
    ..direction = direction;
}

class _CellData extends ContainerBoxParentData<RenderBox> {}

class _RenderCells extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CellData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CellData> {
  double? _thumbAt;
  set thumbAt(double? v) {
    if (v == _thumbAt) return;
    _thumbAt = v;
    markNeedsPaint();
  }

  OutlinedBorder? _thumbShape;
  set thumbShape(OutlinedBorder v) {
    if (v == _thumbShape) return;
    _thumbShape = v;
    markNeedsPaint();
  }

  Color? _thumb;
  set thumb(Color? v) {
    if (v == _thumb) return;
    _thumb = v;
    markNeedsPaint();
  }

  double _gap = 0;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsPaint();
  }

  bool _equal = true;
  set equal(bool v) {
    if (v == _equal) return;
    _equal = v;
    markNeedsLayout();
  }

  bool _expand = false;
  set expand(bool v) {
    if (v == _expand) return;
    _expand = v;
    markNeedsLayout();
  }

  bool _stackWhenNarrow = false;
  set stackWhenNarrow(bool value) {
    if (value == _stackWhenNarrow) return;
    _stackWhenNarrow = value;
    markNeedsLayout();
  }

  double? _cellWidth;
  set cellWidth(double? v) {
    if (v == _cellWidth) return;
    _cellWidth = v;
    markNeedsLayout();
  }

  Set<int> _grow = const {};
  set grow(Set<int> v) {
    if (setEquals(v, _grow)) return;
    _grow = v;
    markNeedsLayout();
  }

  double _least = 0;
  set least(double v) {
    if (v == _least) return;
    _least = v;
    markNeedsLayout();
  }

  double _rim = 0;
  set rim(double v) {
    if (v == _rim) return;
    _rim = v;
    markNeedsPaint();
  }

  TextDirection _direction = TextDirection.ltr;
  set direction(TextDirection v) {
    if (v == _direction) return;
    _direction = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CellData) child.parentData = _CellData();
  }

  List<RenderBox> get _kids => getChildrenAsList();

  /// The width of each cell, the height of the bar, and whether the cells are
  /// below each other.
  (List<double>, double, bool) _measure(BoxConstraints constraints) {
    final kids = _kids;
    if (kids.isEmpty) return (const [], _least, false);
    final room = constraints.maxWidth;
    List<double> widths;
    var stacked = false;
    if (_equal) {
      // [_cellWidth] stands only in an unbounded row; a bounded one hugs the widest cell.
      var one =
          (room.isFinite ? null : _cellWidth) ??
          kids
              .map((k) => k.getMaxIntrinsicWidth(double.infinity))
              .reduce(math.max);
      if (room.isFinite && one * kids.length > room) {
        // Equal cells too wide for the row (large text, a narrow phone): an equal cell would shrink only the longest
        // words. Each cell takes its own words' width instead, the room left shared out; past that, every cell's
        // words shrink by one factor, its face's own room (a default face's padding and gap) held.
        final natural = [
          for (final k in kids) k.getMaxIntrinsicWidth(double.infinity),
        ];
        final sum = natural.fold<double>(0, (a, b) => a + b);
        final n = kids.length;
        // The least width a cell keeps its words whole in: its words and the least room beside them.
        final least = _stackWhenNarrow && sum > room
            ? [
                for (var i = 0; i < n; i++)
                  math.min(
                    natural[i],
                    kids[i].getMinIntrinsicWidth(double.infinity),
                  ),
              ]
            : natural;
        final give = sum - least.fold<double>(0, (a, b) => a + b);
        if (sum <= room) {
          widths = [for (final w in natural) w + (room - sum) / n];
        } else if (_stackWhenNarrow && sum - give <= room) {
          // Only the room beside the words is short: each cell gives of its room alike before the row stacks.
          final share = (sum - room) / give;
          widths = [
            for (var i = 0; i < n; i++)
              natural[i] - (natural[i] - least[i]) * share,
          ];
        } else if (_stackWhenNarrow) {
          stacked = true;
          widths = List.filled(n, room);
        } else {
          const pad = 2 * (14 + ComicTrack.inset);
          final words = natural.map((w) => math.max(0.0, w - pad));
          final total = words.fold<double>(0, (a, b) => a + b);
          final s = total <= 0
              ? 0.0
              : ((room - n * pad) / total).clamp(0.0, 1.0);
          widths = [
            for (final w in natural)
              math.min(w, pad) + s * math.max(0.0, w - pad),
          ];
          final drawn = widths.fold<double>(0, (a, b) => a + b);
          // A row too narrow for even the faces' own room: the cells shrink together.
          if (drawn > room) widths = [for (final w in widths) w * room / drawn];
        }
      } else {
        // Given more than it needs (a tab bar across its column), the cells share it: the fill covers its cells. A
        // track that fills ([ComicTrack.expand]) is given the whole bounded row.
        final given = _expand && room.isFinite ? room : constraints.minWidth;
        if (given > one * kids.length) one = given / kids.length;
        widths = List.filled(kids.length, one);
      }
    } else {
      widths = [
        for (var i = 0; i < kids.length; i++)
          _grow.contains(i) ? 0 : kids[i].getMaxIntrinsicWidth(double.infinity),
      ];
      final fixed = widths.fold<double>(0, (a, b) => a + b);
      final growing = [
        for (var i = 0; i < kids.length; i++)
          if (_grow.contains(i)) i,
      ];
      if (growing.isNotEmpty) {
        final wanted = [
          for (final i in growing)
            kids[i].getMaxIntrinsicWidth(double.infinity),
        ];
        final left = room.isFinite
            ? math.max(0.0, room - fixed)
            : wanted.fold<double>(0, (a, b) => a + b);
        final each = room.isFinite ? left / growing.length : null;
        for (var k = 0; k < growing.length; k++) {
          widths[growing[k]] = each ?? wanted[k];
        }
      } else if (room.isFinite && fixed > room) {
        // The widest give first, down to one width: an icon beside long words keeps its size.
        var left = room, count = widths.length, most = 0.0;
        for (final w in [...widths]..sort()) {
          most = left / count;
          if (w >= most) break;
          left -= w;
          count--;
        }
        widths = [for (final w in widths) math.min(w, most)];
      }
    }
    var height = _least;
    for (var i = 0; i < kids.length; i++) {
      height = math.max(height, kids[i].getMaxIntrinsicHeight(widths[i]));
    }
    return (widths, stacked ? height * kids.length : height, stacked);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) {
    final kids = _kids;
    if (kids.isEmpty) return 0;
    if (_equal) {
      return kids.length *
          kids
              .map((k) => k.getMaxIntrinsicWidth(double.infinity))
              .reduce(math.max);
    }
    return kids.fold<double>(
      0,
      (a, k) => a + k.getMaxIntrinsicWidth(double.infinity),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _measure(BoxConstraints(maxWidth: width)).$2;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _measure(BoxConstraints(maxWidth: width)).$2;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (widths, height, stacked) = _measure(constraints);
    return constraints.constrain(
      Size(
        stacked ? widths.first : widths.fold<double>(0, (a, b) => a + b),
        height,
      ),
    );
  }

  final List<Rect> _cells = [];

  @override
  void performLayout() {
    final (widths, height, stacked) = _measure(constraints);
    final total = stacked
        ? widths.first
        : widths.fold<double>(0, (a, b) => a + b);
    size = constraints.constrain(Size(total, height));
    _cells.clear();
    var x = _direction == TextDirection.rtl ? size.width : 0.0;
    final kids = _kids;
    for (var i = 0; i < kids.length; i++) {
      final w = widths[i];
      final cellHeight = stacked ? size.height / kids.length : size.height;
      kids[i].layout(BoxConstraints.tight(Size(w, cellHeight)));
      final left = stacked
          ? 0.0
          : _direction == TextDirection.rtl
          ? x - w
          : x;
      final top = stacked ? i * cellHeight : 0.0;
      (kids[i].parentData! as _CellData).offset = Offset(left, top);
      _cells.add(Rect.fromLTWH(left, top, w, cellHeight));
      x = _direction == TextDirection.rtl ? x - w : x + w;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final at = _thumbAt, thumb = _thumb, shape = _thumbShape;
    if (at != null && thumb != null && shape != null && _cells.isNotEmpty) {
      final i = at.clamp(0, _cells.length - 1).toDouble();
      final from = _cells[i.floor()], to = _cells[i.ceil()];
      // The cells span the rim's bands above and below; the thumb stands the rim and the gap inside the outline.
      final rect = EdgeInsets.symmetric(
        horizontal: _gap,
        vertical: _gap + _rim,
      ).deflateRect(Rect.lerp(from, to, i - i.floor())!);
      context.canvas.drawPath(
        shape.getOuterPath(rect.shift(offset), textDirection: _direction),
        Paint()..color = thumb,
      );
    }
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The distance from the edge of a field to its text.
const double comicFieldTextStart = 16 + 2.5;

/// [comicFieldTextStart] at the density of [t].
double comicFieldTextStartAt(ComicThemeData t) => t.density
    .padding(const EdgeInsets.symmetric(horizontal: comicFieldTextStart))
    .left;

/// The space inside a field at the density of [t].
EdgeInsetsDirectional comicFieldInset(ComicThemeData t) {
  final p = t.density.padding(
    const EdgeInsets.symmetric(
      horizontal: comicFieldTextStart,
      vertical: ComicSpace.close,
    ),
  );
  return EdgeInsetsDirectional.fromSTEB(p.left, p.top, p.right, p.bottom);
}

/// The largest width of a button that its parent makes wider than its label, in
/// a window from 600 up.
const double comicDropdownMost = 320;

/// [field], marked so that its menu opens at the field and not at its label.
Widget comicDropdownWidth(BuildContext context, Widget field) =>
    ComicAnchorBox(child: field);

/// Marks the box of a field, so that [comicAnchorBoxOf] finds it.
class ComicAnchorBox extends SingleChildRenderObjectWidget {
  /// Creates a [ComicAnchorBox].
  const ComicAnchorBox({super.key, super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) => _RenderAnchorBox();
}

class _RenderAnchorBox extends RenderProxyBox {}

/// The box a menu opens from when anchored on [root]: the one marked part under
/// [root] (a labelled field's box, not its label), or [root] itself when there
/// is none or more than one.
RenderBox comicAnchorBoxOf(RenderBox root) {
  final faces = <RenderBox>[];
  void find(RenderObject at) {
    if (at is _RenderAnchorBox) {
      faces.add(at);
      return;
    }
    at.visitChildren(find);
  }

  find(root);
  return faces.length == 1 ? faces.single : root;
}

/// Keeps a button as wide as its label when its parent would make it wider than
/// [comicDropdownMost], in a window from 600 up.
class ComicButtonWidthLimit extends SingleChildRenderObjectWidget {
  /// Creates a [ComicButtonWidthLimit].
  const ComicButtonWidthLimit({super.key, required Widget super.child});

  @override
  RenderShiftedBox createRenderObject(BuildContext context) =>
      _RenderButtonRoom(
        ComicTheme.of(context).width >= 600,
        Directionality.of(context),
      );

  @override
  void updateRenderObject(BuildContext context, RenderShiftedBox renderObject) {
    (renderObject as _RenderButtonRoom)
      ..wide = ComicTheme.of(context).width >= 600
      ..direction = Directionality.of(context);
  }
}

class _RenderButtonRoom extends RenderShiftedBox {
  _RenderButtonRoom(this._wide, this._direction) : super(null);

  bool _wide;
  set wide(bool value) {
    if (value == _wide) return;
    _wide = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  bool _holds(BoxConstraints c) => _wide && c.minWidth > comicDropdownMost;

  BoxConstraints _inner(RenderBox child, BoxConstraints c) {
    final words = child.getMaxIntrinsicWidth(
      c.hasBoundedHeight ? c.maxHeight : double.infinity,
    );
    return c.copyWith(minWidth: 0, maxWidth: math.min(c.maxWidth, words));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    if (!_holds(constraints)) return child.getDryLayout(constraints);
    final face = child.getDryLayout(_inner(child, constraints));
    return constraints.constrain(face);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final data = child.parentData! as BoxParentData;
    if (!_holds(constraints)) {
      child.layout(constraints, parentUsesSize: true);
      size = child.size;
      data.offset = Offset.zero;
      return;
    }
    child.layout(_inner(child, constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    data.offset = Offset(
      _direction == TextDirection.rtl ? size.width - child.size.width : 0,
      (size.height - child.size.height) / 2,
    );
  }
}

/// The text style in a field with one line.
TextStyle comicFieldText(ComicThemeData t) =>
    t.type.text(16, 1.3, weight: FontWeight.w600);

/// The height that a line of [style] needs inside an outline of [borderWidth],
/// at the user's text size.
double comicOneLineHeight(
  BuildContext context,
  TextStyle style,
  double borderWidth, {
  double capHeight = 0.7,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  final reach = _glyphs[(style, scaler, capHeight)] ??= _measureGlyphs(
    style,
    scaler,
    capHeight,
  );
  // Half the words' box with its clearance, and how far its end stands in from the outline's inner edge.
  final half = reach + ComicSpace.tight;
  final end = comicFieldTextStart - borderWidth - ComicSpace.tight;
  // A round end of radius r holds the box's corner where (r - end)² + half² <= r².
  final radius = end > 0
      ? math.max(half, (half * half + end * end) / (2 * end))
      : half;
  return (2 * (radius + borderWidth)).ceilToDouble();
}

final _glyphs = <(TextStyle, TextScaler, double), double>{};
var _glyphsListen = false;

// The glyphs' farther reach from their capitals' middle.
double _measureGlyphs(TextStyle style, TextScaler scaler, double capHeight) {
  if (!_glyphsListen) {
    // A face loaded after a measure changes its glyphs.
    _glyphsListen = true;
    PaintingBinding.instance.systemFonts.addListener(_glyphs.clear);
  }
  if (_glyphs.length > 64) _glyphs.clear();
  final painter = TextPainter(
    text: TextSpan(text: 'Hg', style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final boxes = painter.getBoxesForSelection(
    const TextSelection(baseOffset: 0, extentOffset: 2),
  );
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  painter.dispose();
  if (boxes.isEmpty) return 0;
  final middle = baseline - scaler.scale(style.fontSize ?? 14) * capHeight / 2;
  final top = boxes.map((b) => b.top).reduce(math.min);
  final bottom = boxes.map((b) => b.bottom).reduce(math.max);
  return math.max(middle - top, bottom - middle);
}
