// How the rows of one group (ComicListSection) take their fill and press marks: as an open menu's rows do, inset a
// few pixels inside the group's rim with the group's corner less that inset, so a lit row is concentric with the
// group, its first and last rows with the group's own corners. A row reaches past the group's padding to that inset
// while its words keep the padding, and the rules next to a lit row (pressed or chosen) stand aside.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The highlighted rows of a group. The lines beside them don't show.
class ComicRowHighlights extends ChangeNotifier {
  RenderBox? _anchor;
  final Set<RenderBox> _highlighted = {};
  bool _disposed = false;

  /// Sets whether [row] is highlighted.
  void mark(RenderBox row, bool highlighted) {
    final changed = highlighted
        ? _highlighted.add(row)
        : _highlighted.remove(row);
    if (changed && !_disposed) notifyListeners();
  }

  /// The top and the bottom of [box] in the group; null when it isn't in the
  /// group.
  (double, double)? spanOf(RenderBox box) {
    final anchor = _anchor;
    if (anchor == null || !anchor.attached || !box.attached || !box.hasSize) {
      return null;
    }
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(anchor),
      Offset.zero & box.size,
    );
    return (rect.top, rect.bottom);
  }

  /// Whether a line from [top] to [bottom] touches a highlighted row.
  bool touches(double top, double bottom) {
    for (final row in _highlighted) {
      final span = spanOf(row);
      if (span == null) continue;
      if ((bottom - span.$1).abs() < 1 || (top - span.$2).abs() < 1) {
        return true;
      }
    }
    return false;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Gives the rows of a group their shape, how far they go to the sides, and
/// which are highlighted.
class ComicRowFrame extends InheritedWidget {
  /// A group with the rows in [child].
  const ComicRowFrame({
    super.key,
    required this.shape,
    this.reach = EdgeInsets.zero,
    this.highlights,
    required super.child,
  });

  /// Takes [child] out of the group, for a row inside another row.
  const ComicRowFrame.off({super.key, required super.child})
    : shape = null,
      reach = EdgeInsets.zero,
      highlights = null;

  /// The shape of a row's background; null outside a group.
  final OutlinedBorder? shape;

  /// How far a row goes into the group's padding at the left and right. Its
  /// text doesn't.
  final EdgeInsets reach;

  /// The highlighted rows of the group.
  final ComicRowHighlights? highlights;

  static ComicRowFrame? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicRowFrame>();

  /// The shape of a row in the group at [context]; null outside a group.
  static OutlinedBorder? maybeOf(BuildContext context) => _of(context)?.shape;

  /// How far a row goes to the sides in the group at [context].
  static EdgeInsets reachOf(BuildContext context) =>
      _of(context)?.reach ?? EdgeInsets.zero;

  /// The highlighted rows of the group at [context].
  static ComicRowHighlights? highlightsOf(BuildContext context) =>
      _of(context)?.highlights;

  /// Whether the row at [context] is beside its action, inside another row.
  static bool besideAction(BuildContext context) {
    final frame = _of(context);
    return frame != null && frame.shape == null;
  }

  /// The extra space above the first row of the group at [context], and below
  /// the last one.
  static EdgeInsets endsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RowEnds>()?.ends ??
      EdgeInsets.zero;

  @override
  bool updateShouldNotify(ComicRowFrame old) =>
      shape != old.shape || reach != old.reach || highlights != old.highlights;
}

/// Tells a row whether it is the first of its list, which has no line above it.
///
/// [ComicList] and [ComicListSection] contain it. A row's own `isFirst`
/// replaces it. Rows inside one child of a list all have the place of that
/// child, so put them into a list of their own.
class ComicListPosition extends InheritedWidget {
  /// Tells [child] whether it is the [first] of its list.
  const ComicListPosition({
    super.key,
    required this.first,
    required super.child,
  });

  /// Whether it is the first of its list.
  final bool first;

  /// Whether the row at [context] is the first of its list: [own], or else what
  /// the list says, or else false.
  static bool isFirst(BuildContext context, [bool? own]) =>
      own ??
      context.dependOnInheritedWidgetOfExactType<ComicListPosition>()?.first ??
      false;

  @override
  bool updateShouldNotify(ComicListPosition old) => first != old.first;
}

/// The rows of a group, below each other.
class ComicRowGroup extends StatefulWidget {
  /// Creates a [ComicRowGroup].
  const ComicRowGroup({
    super.key,
    required this.shape,
    required this.reach,
    this.ends = EdgeInsets.zero,
    required this.children,
  });

  /// The extra space above the first row and below the last one.
  final EdgeInsets ends;

  /// The shape of a row's background.
  final OutlinedBorder shape;

  /// How far a row goes into the group's padding.
  final EdgeInsets reach;

  /// The rows, in order.
  final List<Widget> children;

  @override
  State<ComicRowGroup> createState() => _RowGroupState();
}

class _RowGroupState extends State<ComicRowGroup> {
  final _lights = ComicRowHighlights();

  @override
  void dispose() {
    _lights.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ComicRowFrame(
    shape: widget.shape,
    reach: widget.reach,
    highlights: _lights,
    child: _RowColumn(
      lights: _lights,
      reach: widget.reach,
      children: [
        for (final (i, child) in widget.children.indexed)
          _RowEnds(
            ends: EdgeInsets.only(
              top: i == 0 ? widget.ends.top : 0,
              bottom: i == widget.children.length - 1 ? widget.ends.bottom : 0,
            ),
            // The first and last keep the group's padding; a row among them reaches into it.
            child: Builder(
              builder: (context) => Padding(
                padding: ComicRowFrame.endsOf(context),
                child: ComicListPosition(first: i == 0, child: child),
              ),
            ),
          ),
      ],
    ),
  );
}

class _RowEnds extends InheritedWidget {
  const _RowEnds({required this.ends, required super.child});
  final EdgeInsets ends;
  @override
  bool updateShouldNotify(_RowEnds old) => ends != old.ends;
}

class _RowColumn extends MultiChildRenderObjectWidget {
  const _RowColumn({required this.lights, required this.reach, super.children});
  final ComicRowHighlights lights;
  final EdgeInsets reach;

  @override
  _RenderRowColumn createRenderObject(BuildContext context) =>
      _RenderRowColumn(lights, reach);

  @override
  void updateRenderObject(BuildContext context, _RenderRowColumn renderObject) {
    renderObject
      ..lights = lights
      ..reach = reach;
  }
}

class _RowColumnData extends ContainerBoxParentData<RenderBox> {}

class _RenderRowColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RowColumnData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RowColumnData> {
  _RenderRowColumn(this._lights, this._reach);
  ComicRowHighlights _lights;
  set lights(ComicRowHighlights value) {
    if (value == _lights) return;
    _lights._anchor = null;
    _lights = value;
    if (attached) _lights._anchor = this;
  }

  EdgeInsets _reach;
  set reach(EdgeInsets value) {
    if (value == _reach) return;
    _reach = value;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _lights._anchor = this;
  }

  @override
  void detach() {
    if (_lights._anchor == this) _lights._anchor = null;
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RowColumnData) {
      child.parentData = _RowColumnData();
    }
  }

  // Each row takes the group's whole width and its own height, as a stretched column's do.
  BoxConstraints _inner(BoxConstraints c) => c.hasBoundedWidth
      ? BoxConstraints.tightFor(width: c.maxWidth)
      : const BoxConstraints();

  @override
  double computeMinIntrinsicWidth(double height) {
    var most = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final w = child.getMinIntrinsicWidth(double.infinity);
      if (w > most) most = w;
    }
    return most;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var most = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final w = child.getMaxIntrinsicWidth(double.infinity);
      if (w > most) most = w;
    }
    return most;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    var sum = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      sum += child.getMinIntrinsicHeight(width);
    }
    return sum;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    var sum = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      sum += child.getMaxIntrinsicHeight(width);
    }
    return sum;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final inner = _inner(constraints);
    var height = 0.0, width = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final size = child.getDryLayout(inner);
      height += size.height;
      if (size.width > width) width = size.width;
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void performLayout() {
    final inner = _inner(constraints);
    var y = 0.0, width = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(inner, parentUsesSize: true);
      (child.parentData! as _RowColumnData).offset = Offset(0, y);
      y += child.size.height;
      if (child.size.width > width) width = child.size.width;
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// Paints a row up to [reach] beyond its place at the sides. A press counts
/// only in its place.
class ComicRowReach extends SingleChildRenderObjectWidget {
  /// [child], painted up to [reach] beyond its place.
  const ComicRowReach({super.key, required this.reach, required super.child});

  /// How far it goes on each side.
  final EdgeInsets reach;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderComicRowReach(reach);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderComicRowReach renderObject,
  ) {
    renderObject.reach = reach;
  }
}

/// The render object of [ComicRowReach].
class RenderComicRowReach extends RenderShiftedBox {
  /// Creates a [RenderComicRowReach].
  RenderComicRowReach(this._reach) : super(null);
  EdgeInsets _reach;

  /// How far it goes on each side.
  set reach(EdgeInsets value) {
    if (value == _reach) return;
    _reach = value;
    markNeedsLayout();
  }

  double get _wide => _reach.left + _reach.right;
  double get _tall => _reach.top + _reach.bottom;

  BoxConstraints _grown(BoxConstraints c) => BoxConstraints(
    minWidth: c.minWidth + _wide,
    maxWidth: c.hasBoundedWidth ? c.maxWidth + _wide : double.infinity,
    minHeight: c.minHeight + _tall,
    maxHeight: c.hasBoundedHeight ? c.maxHeight + _tall : double.infinity,
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      ((child?.getMinIntrinsicWidth(height) ?? 0) - _wide).clamp(
        0,
        double.infinity,
      );
  @override
  double computeMaxIntrinsicWidth(double height) =>
      ((child?.getMaxIntrinsicWidth(height) ?? 0) - _wide).clamp(
        0,
        double.infinity,
      );
  @override
  double computeMinIntrinsicHeight(double width) =>
      ((child?.getMinIntrinsicHeight(width + _wide) ?? 0) - _tall).clamp(
        0,
        double.infinity,
      );
  @override
  double computeMaxIntrinsicHeight(double width) =>
      ((child?.getMaxIntrinsicHeight(width + _wide) ?? 0) - _tall).clamp(
        0,
        double.infinity,
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final size = child.getDryLayout(_grown(constraints));
    return constraints.constrain(Size(size.width - _wide, size.height - _tall));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_grown(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(
      -_reach.left,
      -_reach.top,
    );
    size = constraints.constrain(
      Size(child.size.width - _wide, child.size.height - _tall),
    );
  }

  // A screen reader outlines the slot, as a tap reaches it; the reach outside is drawn only.
  @override
  Rect? describeSemanticsClip(RenderObject? child) => Offset.zero & size;
}

/// Marks a row of a group as highlighted, so that the lines beside it don't
/// show.
class ComicRowHighlight extends SingleChildRenderObjectWidget {
  /// Marks [child] in [highlights] while [highlighted] is true.
  const ComicRowHighlight({
    super.key,
    required this.highlights,
    required this.highlighted,
    required super.child,
  });

  /// The highlighted rows of the group.
  final ComicRowHighlights highlights;

  /// Whether the row is highlighted.
  final bool highlighted;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderComicRowHighlight(highlights, highlighted);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderComicRowHighlight renderObject,
  ) {
    renderObject
      ..highlights = highlights
      ..highlighted = highlighted;
  }
}

/// The render object of [ComicRowHighlight].
class RenderComicRowHighlight extends RenderProxyBox {
  /// Creates a [RenderComicRowHighlight].
  RenderComicRowHighlight(this._highlights, this._highlighted);
  ComicRowHighlights _highlights;

  // The whole row, as the group lays it out: the nearest [ComicRowReach] around this, whose edges meet the rules.
  RenderBox get _row {
    for (var node = parent; node != null; node = node.parent) {
      if (node is RenderComicRowReach) return node;
    }
    return this;
  }

  RenderBox? _marked;

  void _mark() {
    final row = attached && _highlighted ? _row : null;
    if (_marked != null && _marked != row) _highlights.mark(_marked!, false);
    if (row != null) _highlights.mark(row, true);
    _marked = row;
  }

  /// The highlighted rows of the group.
  set highlights(ComicRowHighlights value) {
    if (value == _highlights) return;
    if (_marked != null) _highlights.mark(_marked!, false);
    _marked = null;
    _highlights = value;
    _mark();
  }

  bool _highlighted;

  /// Whether the row is highlighted.
  set highlighted(bool value) {
    if (value == _highlighted) return;
    _highlighted = value;
    _mark();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _mark();
  }

  @override
  void detach() {
    if (_marked != null) _highlights.mark(_marked!, false);
    _marked = null;
    super.detach();
  }
}
