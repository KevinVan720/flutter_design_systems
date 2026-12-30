/// How the columns of a table share its width, and the background of a table
/// that scrolls sideways.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gaps and widths of columns.
abstract final class MinimalColumnMetrics {
  /// The gap between two columns. After a column of numbers or ids it never
  /// gets smaller.
  static const double gap = 16;

  /// The gap when there is little room.
  static const double tightGap = 8;

  /// The least width of a column that has none of its own, at normal text size.
  static const double minShared = 72;
}

/// What a column needs.
@immutable
class MinimalPlanColumn {
  /// A column of [width], which can shrink to [least]; without one it keeps its
  /// width.
  const MinimalPlanColumn.fixed(
    double this.width, {
    double? least,
    this.figures = false,
  }) : least = least ?? width,
       want = width,
       flex = 0,
       assert(least == null || least <= width);

  /// A column that needs [want], never gets less than [least], and shares what
  /// is left over by [flex].
  const MinimalPlanColumn.shared({
    required this.want,
    required this.least,
    this.flex = 1,
    this.figures = false,
  }) : width = null,
       assert(least <= want);

  /// Its own width; null for one that shares the rest.
  final double? width;

  /// The least width it gets.
  final double least;

  /// The width its content needs.
  final double want;

  /// Its share of what is left over.
  final int flex;

  /// Whether it holds numbers or ids, so that the gap after it never gets
  /// smaller.
  final bool figures;

  /// Whether it shares the rest.
  bool get shared => width == null;
}

/// The widths of the columns and the gaps between them.
@immutable
class MinimalColumnPlan {
  /// [widths] with [gaps] between them.
  const MinimalColumnPlan(this.widths, this.gaps);

  /// The width of each column.
  final List<double> widths;

  /// The gap after each column but the last.
  final List<double> gaps;

  /// The gap before column [i], which can't be the first.
  double gapBefore(int i) => gaps[i - 1];
}

/// Whether the gap before column [i] never gets smaller.
bool _held(List<MinimalPlanColumn> columns, int i) => columns[i - 1].figures;

/// The least width of [columns]. A table with less room scrolls sideways.
double minimalLeastExtent(List<MinimalPlanColumn> columns) {
  var extent = 0.0;
  for (final (i, column) in columns.indexed) {
    if (i > 0) {
      extent += _held(columns, i)
          ? MinimalColumnMetrics.gap
          : MinimalColumnMetrics.tightGap;
    }
    extent += column.least;
  }
  return extent;
}

/// The width of [columns] with nothing cut, for a table that scrolls sideways.
double minimalWholeExtent(List<MinimalPlanColumn> columns) {
  var extent = math.max(columns.length - 1, 0) * MinimalColumnMetrics.gap;
  for (final column in columns) {
    extent += column.width ?? column.want;
  }
  return extent;
}

/// The widths of [columns] in [room]. When there is too little, the columns
/// with their own width shrink to their content first, then the gaps, then the
/// others.
MinimalColumnPlan minimalPlanColumns(
  List<MinimalPlanColumn> columns,
  double room,
) {
  final gaps = math.max(columns.length - 1, 0);
  // The gaps that may close: all but those after a column of figures.
  var closing = 0;
  for (var i = 1; i < columns.length; i++) {
    if (!_held(columns, i)) closing++;
  }
  var fixed = 0.0;
  var slack = 0.0;
  var wants = 0.0;
  for (final column in columns) {
    if (column.width case final width?) {
      fixed += width;
      slack += width - column.least;
    } else {
      wants += column.want;
    }
  }
  var gap = MinimalColumnMetrics.gap;
  var free = room - fixed - gap * gaps;
  // The fixed columns' air past their content.
  var given = 0.0;
  if (free < wants && slack > 0) {
    given = math.min(wants - free, slack);
    free += given;
  }
  // The gaps that may close, down to the tight one.
  if (free < wants && closing > 0) {
    final close = math.min(
      (wants - free) / closing,
      MinimalColumnMetrics.gap - MinimalColumnMetrics.tightGap,
    );
    gap -= close;
    free += close * closing;
  }
  final shared = _share(columns, free, wants);
  return MinimalColumnPlan(
    [
      for (final (i, column) in columns.indexed)
        if (column.width case final width?)
          slack > 0 ? width - (width - column.least) * given / slack : width
        else
          shared[i]!,
    ],
    [
      for (var i = 1; i < columns.length; i++)
        _held(columns, i) ? MinimalColumnMetrics.gap : gap,
    ],
  );
}

/// How much of [free] each column that shares it gets.
Map<int, double> _share(
  List<MinimalPlanColumn> columns,
  double free,
  double wants,
) {
  final shared = [
    for (final (i, column) in columns.indexed)
      if (column.shared) (i, column),
  ];
  if (shared.isEmpty) return const {};
  if (free >= wants) {
    final flexes = shared.fold(0, (sum, s) => sum + math.max(s.$2.flex, 1));
    final over = free - wants;
    return {
      for (final (i, column) in shared)
        i: column.want + over * math.max(column.flex, 1) / flexes,
    };
  }
  // Cut every column to one level, weighted by flex: a column under the
  // level keeps its want, none goes under its least.
  double at(double level, MinimalPlanColumn column) =>
      clampDouble(level * math.max(column.flex, 1), column.least, column.want);
  var low = 0.0;
  var high = shared.fold(
    0.0,
    (top, s) => math.max(top, s.$2.want / math.max(s.$2.flex, 1)),
  );
  for (var step = 0; step < 48; step++) {
    final mid = (low + high) / 2;
    final total = shared.fold(0.0, (sum, s) => sum + at(mid, s.$2));
    if (total > free) {
      high = mid;
    } else {
      low = mid;
    }
  }
  return {for (final (i, column) in shared) i: at(low, column)};
}

/// The background of a table that scrolls sideways. It draws the header, the
/// selected rows and the lines across the whole width, while the text fades at
/// the edge.
class MinimalTableBackground extends StatefulWidget {
  /// A background below [child].
  const MinimalTableBackground({super.key, required this.child});

  /// The table that scrolls.
  final Widget child;

  /// Whether [context] is on one, which then draws the colours and the lines of
  /// a row.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroundScope>() != null;

  @override
  State<MinimalTableBackground> createState() => _MinimalTableGroundState();
}

class _MinimalTableGroundState extends State<MinimalTableBackground> {
  // Rows scrolling up and down under a held header move on the ground,
  // which draws them again; a sideways scroll moves nothing it draws.
  bool _scrolled(ScrollNotification n) {
    if (n.metrics.axis == Axis.vertical) {
      context.findRenderObject()?.markNeedsPaint();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => _Ground(
    child: NotificationListener<ScrollNotification>(
      onNotification: _scrolled,
      child: _GroundScope(child: widget.child),
    ),
  );
}

class _GroundScope extends InheritedWidget {
  const _GroundScope({required super.child});

  @override
  bool updateShouldNotify(_GroundScope oldWidget) => false;
}

class _Ground extends SingleChildRenderObjectWidget {
  const _Ground({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGround();
}

class _RenderGround extends RenderProxyBox {
  /// The rows on it.
  final Set<_RenderGroundRow> _rows = <_RenderGroundRow>{};

  // Its own layer, so rows moving under a held header repaint the ground
  // alone.
  @override
  bool get isRepaintBoundary => true;

  void _changed() {
    if (attached) markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final frame = offset & size;
    final canvas = context.canvas;
    // A row's height, across the whole frame.
    Rect across(_RenderGroundRow row) {
      final box = MatrixUtils.transformRect(
        row.getTransformTo(this),
        Offset.zero & row.size,
      ).shift(offset);
      return Rect.fromLTRB(frame.left, box.top, frame.right, box.bottom);
    }

    final laid = [
      for (final row in _rows)
        if (row.attached && row.hasSize) row,
    ];
    // The rows stop under the header's band (a held header's rows scroll
    // up under it); the band is drawn last.
    double? under;
    for (final row in laid) {
      if (row._header) {
        final foot = across(row).bottom;
        under = under == null ? foot : math.max(under, foot);
      }
    }
    canvas
      ..save()
      ..clipRect(frame)
      ..save();
    if (under != null) {
      canvas.clipRect(
        Rect.fromLTRB(frame.left, under, frame.right, frame.bottom),
      );
    }
    for (final row in laid) {
      if (!row._header) row._paintOn(canvas, across(row));
    }
    canvas.restore();
    for (final row in laid) {
      if (row._header) row._paintOn(canvas, across(row));
    }
    canvas.restore();
    super.paint(context, offset);
  }
}

/// Gives the colour and the lines of a row to the [MinimalTableBackground]
/// around it. Without one it draws nothing.
class MinimalTableBackgroundRow extends SingleChildRenderObjectWidget {
  /// The background of [child].
  const MinimalTableBackgroundRow({
    super.key,
    this.fill,
    this.top = BorderSide.none,
    this.bottom = BorderSide.none,
    this.opacity = 1,
    this.header = false,
    super.child,
  });

  /// Its colour; null for none.
  final Color? fill;

  /// The line above it.
  final BorderSide top;

  /// The line below it.
  final BorderSide bottom;

  /// Its opacity.
  final double opacity;

  /// Whether it is the header, which is drawn over the other rows.
  final bool header;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGroundRow(
    fill: fill,
    top: top,
    bottom: bottom,
    opacity: opacity,
    header: header,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderGroundRow)
      ..fill = fill
      ..top = top
      ..bottom = bottom
      ..opacity = opacity
      ..header = header;
  }
}

class _RenderGroundRow extends RenderProxyBox {
  _RenderGroundRow({
    required this._fill,
    required this._top,
    required this._bottom,
    required this._opacity,
    required this._header,
  });

  /// The background it is on.
  _RenderGround? _ground;

  Color? _fill;
  set fill(Color? value) {
    if (value == _fill) return;
    _fill = value;
    _ground?._changed();
  }

  BorderSide _top;
  set top(BorderSide value) {
    if (value == _top) return;
    _top = value;
    _ground?._changed();
  }

  BorderSide _bottom;
  set bottom(BorderSide value) {
    if (value == _bottom) return;
    _bottom = value;
    _ground?._changed();
  }

  double _opacity;
  set opacity(double value) {
    if (value == _opacity) return;
    _opacity = value;
    _ground?._changed();
  }

  bool _header;
  set header(bool value) {
    if (value == _header) return;
    _header = value;
    _ground?._changed();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var node = parent;
    while (node != null && node is! _RenderGround) {
      node = node.parent;
    }
    final ground = node is _RenderGround ? node : null;
    ground?._rows.add(this);
    ground?._changed();
    _ground = ground;
  }

  @override
  void detach() {
    final ground = _ground;
    ground?._rows.remove(this);
    ground?._changed();
    _ground = null;
    super.detach();
  }

  @override
  void performLayout() {
    super.performLayout();
    // Laid out again, it may stand elsewhere on the ground.
    _ground?._changed();
  }

  void _paintOn(Canvas canvas, Rect across) {
    Paint ink(Color colour) =>
        Paint()..color = colour.withValues(alpha: colour.a * _opacity);
    final fill = _fill;
    if (fill != null && fill.a > 0) canvas.drawRect(across, ink(fill));
    if (_top.style != BorderStyle.none && _top.width > 0) {
      canvas.drawRect(
        Rect.fromLTWH(across.left, across.top, across.width, _top.width),
        ink(_top.color),
      );
    }
    if (_bottom.style != BorderStyle.none && _bottom.width > 0) {
      canvas.drawRect(
        Rect.fromLTWH(
          across.left,
          across.bottom - _bottom.width,
          across.width,
          _bottom.width,
        ),
        ink(_bottom.color),
      );
    }
  }
}
