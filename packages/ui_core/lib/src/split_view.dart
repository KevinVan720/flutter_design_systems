/// A resizable split, headless: two panes and a divider between them that a
/// drag, the arrows (a [RawValueHandle]) and a screen reader's slider
/// move, and Enter collapses the first pane and brings it back. Nest one
/// in another for three or more panes.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';
import 'internal/key_owner.dart';
import 'localizations.dart';
import 'value_handle.dart';

/// Builds a split view's divider for its [states] (focused while the
/// keyboard is on it, hovered, pressed while dragged).
///
/// {@category Layout}
typedef RawDividerBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Axis axis,
);

/// [first] and [second] side by side (or stacked, [axis] vertical), split
/// at [fraction] of the room (the first pane's share).
///
/// ```dart
/// RawSplitView(
///   first: const SizedBox(),
///   second: const SizedBox(),
///   dividerBuilder: (context, states, axis) =>
///       const ColoredBox(color: Color(0xFFDDDDDD)),
/// )
/// ```
///
/// {@category Layout}
class RawSplitView extends StatefulWidget {
  /// A split of [first] and [second].
  const RawSplitView({
    super.key,
    required this.first,
    required this.second,
    required this.dividerBuilder,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.dividerThickness = 1,
    this.hitExtent = 12,
    this.step = 0.02,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(fraction == null || (fraction >= 0 && fraction <= 1)),
       assert(initialFraction >= 0 && initialFraction <= 1),
       assert(minFirst >= 0 && minSecond >= 0),
       assert(dividerThickness >= 0 && hitExtent >= 0),
       assert(step > 0);

  /// The first pane (the start side, or the top).
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Paints the divider (its [dividerThickness] across the run).
  final RawDividerBuilder dividerBuilder;

  /// Side by side ([Axis.horizontal]) or stacked.
  final Axis axis;

  /// The first pane's share, when the app holds it; null: the view holds
  /// it, from [initialFraction].
  final double? fraction;

  /// Where a view that holds its own share starts.
  final double initialFraction;

  /// A drag's, a key's or a screen reader's new share.
  final ValueChanged<double>? onChanged;

  /// The first pane's least size.
  final double minFirst;

  /// The second pane's least size.
  final double minSecond;

  /// The divider's thickness in the layout.
  final double dividerThickness;

  /// The divider's pointer target across the run (over both panes' edges).
  final double hitExtent;

  /// An arrow's change in share.
  final double step;

  /// What a screen reader calls the divider; null:
  /// [RawWidgetsLocalizations.splitViewHandleLabel].
  final String? semanticLabel;

  /// The divider's focus.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether the divider takes focus when it first appears.
  final bool autofocus;

  @override
  State<RawSplitView> createState() => _RawSplitViewState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawDividerBuilder>.has(
          'dividerBuilder',
          dividerBuilder,
        ),
      )
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(
        DoubleProperty('initialFraction', initialFraction, defaultValue: 0.5),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('minFirst', minFirst, defaultValue: 0))
      ..add(DoubleProperty('minSecond', minSecond, defaultValue: 0))
      ..add(
        DoubleProperty('dividerThickness', dividerThickness, defaultValue: 1),
      )
      ..add(DoubleProperty('hitExtent', hitExtent, defaultValue: 12))
      ..add(DoubleProperty('step', step, defaultValue: 0.02))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawSplitViewState extends State<RawSplitView> {
  late double _own = widget.initialFraction;
  double? _restore;
  bool _dragging = false;
  // Where the pointer went down along the run, and how long the first pane is
  // by it, past a limit too: the divider waits there for the pointer.
  double _pressed = 0;
  double _reach = 0;

  double get _fraction => widget.fraction ?? _own;

  void _set(double f) {
    if (widget.fraction == null) setState(() => _own = f);
    widget.onChanged?.call(f);
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = widget.axis == Axis.horizontal;
    final rtl = horizontal && Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        final total =
            (horizontal ? box.maxWidth : box.maxHeight) -
            widget.dividerThickness;
        final lo = total <= 0 ? 0.0 : (widget.minFirst / total).clamp(0.0, 1.0);
        final hi = total <= 0
            ? 1.0
            : (1 - widget.minSecond / total).clamp(lo, 1.0);
        final f = _fraction.clamp(lo, hi);
        final a = total * f;
        final d = widget.dividerThickness;
        final hit = widget.hitExtent < d ? d : widget.hitExtent;

        double along(Offset at) => horizontal ? (rtl ? -at.dx : at.dx) : at.dy;

        void down(DragDownDetails details) =>
            _pressed = along(details.localPosition);

        void start(DragStartDetails details) {
          // A mouse has moved a little by now. A finger has by more, which
          // would be a jump.
          _reach = a;
          if (details.kind == PointerDeviceKind.mouse) {
            _reach += along(details.localPosition) - _pressed;
          }
          setState(() => _dragging = true);
        }

        void drag(DragUpdateDetails details) {
          if (total <= 0) return;
          _reach += along(details.delta);
          final next = (_reach / total).clamp(lo, hi);
          if (next != f) _set(next);
        }

        void end([DragEndDetails? _]) => setState(() => _dragging = false);

        final resize = horizontal
            ? SystemMouseCursors.resizeLeftRight
            : SystemMouseCursors.resizeUpDown;
        final handle = RawValueHandle(
          value: f,
          min: lo,
          max: hi,
          step: widget.step,
          axis: widget.axis,
          growsToward: VerticalDirection.down,
          dragging: _dragging,
          minimumSize: Size.zero,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          // A divider resizes the panes: the resize cursor along its axis.
          mouseCursor: resize,
          semanticLabel:
              widget.semanticLabel ??
              RawWidgetsLocalizations.of(context).splitViewHandleLabel,
          onChanged: (v) {
            _restore = null;
            _set(v);
          },
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent ||
                event.logicalKey != LogicalKeyboardKey.enter ||
                isShortcutHeld) {
              return KeyEventResult.ignored;
            }
            final back = _restore;
            if (back != null) {
              _restore = null;
              _set(back.clamp(lo, hi));
            } else if (f > lo) {
              _restore = f;
              _set(lo);
            }
            return KeyEventResult.handled;
          },
          builder: (context, states) => SizedBox.expand(
            child: Center(
              child: SizedBox(
                width: horizontal ? d : null,
                height: horizontal ? null : d,
                child: widget.dividerBuilder(context, states, widget.axis),
              ),
            ),
          ),
        );

        final grip = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragDown: horizontal ? down : null,
          onHorizontalDragStart: horizontal ? start : null,
          onHorizontalDragUpdate: horizontal ? drag : null,
          onHorizontalDragEnd: horizontal ? end : null,
          onHorizontalDragCancel: horizontal ? end : null,
          onVerticalDragDown: horizontal ? null : down,
          onVerticalDragStart: horizontal ? null : start,
          onVerticalDragUpdate: horizontal ? null : drag,
          onVerticalDragEnd: horizontal ? null : end,
          onVerticalDragCancel: horizontal ? null : end,
          child: handle,
        );
        final at = a + d / 2 - hit / 2;

        return Stack(
          children: [
            _Panes(
              axis: widget.axis,
              rtl: rtl,
              extent: a,
              gap: d,
              children: [widget.first, widget.second],
            ),
            if (horizontal)
              Positioned(
                left: rtl ? total + d - at - hit : at,
                width: hit,
                top: 0,
                bottom: 0,
                child: grip,
              )
            else
              Positioned(top: at, height: hit, left: 0, right: 0, child: grip),
            // While the divider is dragged, the resize cursor over both
            // panes too: a quick hand is past the divider until a frame
            // brings it, and the cursor holds, as RawRangeSlider's track
            // holds grabbing. Letting the pointer through; deferring at
            // rest.
            Positioned.fill(
              child: MouseRegion(
                opaque: false,
                cursor: _dragging ? resize : MouseCursor.defer,
              ),
            ),
          ],
        );
      },
    );
  }
}

// The two panes, the first [extent] long along [axis] and the second after a
// [gap]. Both fill the room across; where there is no end to it (a page that
// scrolls), both are as tall as the taller.
class _Panes extends MultiChildRenderObjectWidget {
  const _Panes({
    required this.axis,
    required this.rtl,
    required this.extent,
    required this.gap,
    required super.children,
  });

  final Axis axis;
  final bool rtl;
  final double extent;
  final double gap;

  @override
  _RenderPanes createRenderObject(BuildContext context) =>
      _RenderPanes(axis, rtl: rtl, extent: extent, gap: gap);

  @override
  void updateRenderObject(BuildContext context, _RenderPanes renderObject) =>
      renderObject.split(axis, rtl: rtl, extent: extent, gap: gap);
}

class _PaneParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderPanes extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PaneParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PaneParentData>
    implements RawPaintsNothing {
  _RenderPanes(
    this._axis, {
    required this._rtl,
    required this._extent,
    required this._gap,
  });

  Axis _axis;
  bool _rtl;
  double _extent;
  double _gap;

  void split(
    Axis axis, {
    required bool rtl,
    required double extent,
    required double gap,
  }) {
    if (axis == _axis && rtl == _rtl && extent == _extent && gap == _gap) {
      return;
    }
    _axis = axis;
    _rtl = rtl;
    _extent = extent;
    _gap = gap;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PaneParentData) {
      child.parentData = _PaneParentData();
    }
  }

  @override
  void performLayout() {
    final horizontal = _axis == Axis.horizontal;
    final run = horizontal ? constraints.maxWidth : constraints.maxHeight;
    final first = firstChild!;
    final second = childAfter(first)!;
    final panes = [
      (first, 0.0, _extent),
      (second, _extent + _gap, math.max(0.0, run - _gap - _extent)),
    ];
    var across = horizontal ? constraints.maxHeight : constraints.maxWidth;
    if (!across.isFinite) {
      across = 0;
      for (final (pane, _, extent) in panes) {
        pane.layout(
          horizontal
              ? BoxConstraints.tightFor(width: extent)
              : BoxConstraints.tightFor(height: extent),
          parentUsesSize: true,
        );
        across = math.max(
          across,
          horizontal ? pane.size.height : pane.size.width,
        );
      }
    }
    for (final (pane, start, extent) in panes) {
      pane.layout(
        BoxConstraints.tight(
          horizontal ? Size(extent, across) : Size(across, extent),
        ),
      );
      (pane.parentData! as _PaneParentData).offset = horizontal
          ? Offset(_rtl ? run - start - extent : start, 0)
          : Offset(0, start);
    }
    size = horizontal ? Size(run, across) : Size(across, run);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    if (constraints.hasBoundedWidth && constraints.hasBoundedHeight) {
      return constraints.biggest;
    }
    final horizontal = _axis == Axis.horizontal;
    final run = horizontal ? constraints.maxWidth : constraints.maxHeight;
    double across(RenderBox pane, double extent) {
      final size = pane.getDryLayout(
        horizontal
            ? BoxConstraints.tightFor(width: extent)
            : BoxConstraints.tightFor(height: extent),
      );
      return horizontal ? size.height : size.width;
    }

    final first = firstChild!;
    final most = math.max(
      across(first, _extent),
      across(childAfter(first)!, math.max(0, run - _gap - _extent)),
    );
    return horizontal ? Size(run, most) : Size(most, run);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
