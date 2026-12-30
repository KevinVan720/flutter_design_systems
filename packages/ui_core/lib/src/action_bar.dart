/// A row of buttons for a dialog or a sheet.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';

/// A row of buttons for a dialog or a sheet that puts them one below the other
/// when they don't fit side by side.
///
/// Give them in reading order, the one that cancels first and the one that
/// confirms last. In a column the last one stands on top, and all are as wide
/// as the bar. It draws nothing itself.
///
/// ```dart
/// RawActionBar(
///   children: [Text('Cancel'), Text('Discard'), Text('Save changes')],
/// )
/// ```
///
/// {@category Controls}
class RawActionBar extends MultiChildRenderObjectWidget {
  /// A bar of [children] in reading order: the one that cancels first, the one
  /// that confirms last.
  const RawActionBar({
    super.key,
    this.spacing = 8,
    this.overflowSpacing = 8,
    this.alignment = MainAxisAlignment.end,
    this.expanded = false,
    this.onStackedChanged,
    super.children,
  }) : assert(spacing >= 0 && overflowSpacing >= 0);

  /// The space between buttons side by side.
  final double spacing;

  /// The space between buttons one below the other.
  final double overflowSpacing;

  /// Where the buttons stand when they are side by side; at the end by default.
  /// Not used with [expanded].
  final MainAxisAlignment alignment;

  /// Whether buttons side by side share the whole width equally.
  final bool expanded;

  /// Called with true when the buttons change to one below the other, and with
  /// false when they change back.
  final ValueChanged<bool>? onStackedChanged;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderActionBar(
    spacing: spacing,
    overflowSpacing: overflowSpacing,
    alignment: alignment,
    expanded: expanded,
    onStackedChanged: onStackedChanged,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderActionBar)
      ..spacing = spacing
      ..overflowSpacing = overflowSpacing
      ..alignment = alignment
      ..expanded = expanded
      ..onStackedChanged = onStackedChanged
      ..textDirection = Directionality.of(context);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('spacing', spacing, defaultValue: 8))
      ..add(DoubleProperty('overflowSpacing', overflowSpacing, defaultValue: 8))
      ..add(
        EnumProperty<MainAxisAlignment>(
          'alignment',
          alignment,
          defaultValue: MainAxisAlignment.end,
        ),
      )
      ..add(
        FlagProperty(
          'expanded',
          value: expanded,
          ifTrue: 'expanded',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onStackedChanged',
          onStackedChanged,
        ),
      );
  }
}

class _ActionBarParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderActionBar extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ActionBarParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ActionBarParentData>
    implements RawPaintsNothing {
  _RenderActionBar({
    required this._spacing,
    required this._overflowSpacing,
    required this._alignment,
    required this._expanded,
    required this.onStackedChanged,
    required this._textDirection,
  });

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _overflowSpacing;
  set overflowSpacing(double value) {
    if (value == _overflowSpacing) return;
    _overflowSpacing = value;
    markNeedsLayout();
  }

  MainAxisAlignment _alignment;
  set alignment(MainAxisAlignment value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  bool _expanded;
  set expanded(bool value) {
    if (value == _expanded) return;
    _expanded = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  ValueChanged<bool>? onStackedChanged;
  bool? _reported;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ActionBarParentData) {
      child.parentData = _ActionBarParentData();
    }
  }

  List<RenderBox> get _children => getChildrenAsList();

  double _gaps(int count, double gap) => gap * math.max(0, count - 1);

  // The width side by side: each action's widest content (or the widest
  // one's, every share being as wide) and the gaps.
  double get _rowWidth {
    final children = _children;
    if (children.isEmpty) return 0;
    var sum = 0.0;
    var widest = 0.0;
    for (final c in children) {
      final w = c.getMaxIntrinsicWidth(double.infinity);
      sum += w;
      widest = math.max(widest, w);
    }
    return (_expanded ? widest * children.length : sum) +
        _gaps(children.length, _spacing);
  }

  // The width a stack takes with no width given: the widest action's.
  double get _columnWidth => _children.fold(
    0.0,
    (w, c) => math.max(w, c.getMaxIntrinsicWidth(double.infinity)),
  );

  @override
  double computeMinIntrinsicWidth(double height) => _children.fold(
    0.0,
    (w, c) => math.max(w, c.getMinIntrinsicWidth(double.infinity)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _rowWidth;

  @override
  double computeMinIntrinsicHeight(double width) => _height(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width);

  double _height(double width) {
    final children = _children;
    if (children.isEmpty) return 0;
    if (_rowWidth <= width) {
      return children.fold(
        0.0,
        (h, c) => math.max(h, c.getMaxIntrinsicHeight(double.infinity)),
      );
    }
    final column = width.isFinite ? width : _columnWidth;
    return children.fold(0.0, (h, c) => h + c.getMaxIntrinsicHeight(column)) +
        _gaps(children.length, _overflowSpacing);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    double? highest;
    _layout(
      constraints,
      dry: true,
      place: (child, given, offset) {
        final at = child.getDryBaseline(given, baseline);
        if (at == null) return;
        highest = math.min(highest ?? double.infinity, at + offset.dy);
      },
    );
    return highest;
  }

  @override
  void performLayout() {
    size = _layout(
      constraints,
      dry: false,
      place: (child, _, offset) =>
          (child.parentData! as _ActionBarParentData).offset = offset,
    );
  }

  // [place] hears the constraints and the place of each action.
  Size _layout(
    BoxConstraints constraints, {
    required bool dry,
    void Function(RenderBox child, BoxConstraints given, Offset offset)? place,
  }) {
    final children = _children;
    if (children.isEmpty) return constraints.smallest;
    final room = constraints.maxWidth;
    final row = _rowWidth;
    final stacked = row > room + precisionErrorTolerance;
    Size lay(RenderBox c, BoxConstraints given) => dry
        ? c.getDryLayout(given)
        : (c..layout(given, parentUsesSize: true)).size;
    final rtl = _textDirection == TextDirection.rtl;
    Size size;
    if (!stacked) {
      final width = room.isFinite ? room : row;
      final share = _expanded
          ? (width - _gaps(children.length, _spacing)) / children.length
          : null;
      BoxConstraints given(RenderBox c) => share != null
          ? BoxConstraints.tightFor(width: share)
          : BoxConstraints(maxWidth: c.getMaxIntrinsicWidth(double.infinity));
      final sizes = [for (final c in children) lay(c, given(c))];
      final height = sizes.fold(0.0, (h, s) => math.max(h, s.height));
      size = constraints.constrain(Size(width, height));
      if (place != null) {
        final used =
            sizes.fold(0.0, (w, s) => w + s.width) +
            _gaps(children.length, _spacing);
        final free = math.max(0.0, size.width - used);
        final n = children.length;
        // From the start edge: where the first action goes and the gap
        // between neighbours.
        final (lead, between) = share != null
            ? (0.0, _spacing)
            : switch (_alignment) {
                MainAxisAlignment.start => (0.0, _spacing),
                MainAxisAlignment.end => (free, _spacing),
                MainAxisAlignment.center => (free / 2, _spacing),
                MainAxisAlignment.spaceBetween =>
                  n > 1 ? (0.0, _spacing + free / (n - 1)) : (0.0, _spacing),
                MainAxisAlignment.spaceAround => (
                  free / n / 2,
                  _spacing + free / n,
                ),
                MainAxisAlignment.spaceEvenly => (
                  free / (n + 1),
                  _spacing + free / (n + 1),
                ),
              };
        var along = lead;
        for (final (i, c) in children.indexed) {
          final s = sizes[i];
          place(
            c,
            given(c),
            Offset(
              rtl ? size.width - along - s.width : along,
              (size.height - s.height) / 2,
            ),
          );
          along += s.width + between;
        }
      }
    } else {
      final width = room.isFinite ? room : _columnWidth;
      final tight = BoxConstraints.tightFor(width: width);
      // The last on top, each as wide as the bar.
      var y = 0.0;
      for (final c in children.reversed) {
        final s = lay(c, tight);
        place?.call(c, tight, Offset(0, y));
        y += s.height + _overflowSpacing;
      }
      size = constraints.constrain(Size(width, y - _overflowSpacing));
    }
    // The first layout side by side is the default, and not told.
    if (!dry && _reported != stacked) {
      final first = _reported == null;
      _reported = stacked;
      final report = onStackedChanged;
      if (report != null && (stacked || !first)) {
        // Told after the frame: the look may build again, now knowing.
        SchedulerBinding.instance.addPostFrameCallback((_) => report(stacked));
      }
    }
    return size;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
