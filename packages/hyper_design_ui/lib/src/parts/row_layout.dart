import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

enum _Slot { lead, words, end }

/// A row of what leads it, its words and what stands at its end; where the
/// words and the end have no room side by side (large text, a narrow list),
/// the end goes under the words. Not exported.
///
/// A checkbox, a switch and a key stand in it as they are drawn: the rest of
/// the area a finger reaches lies over the row's padding and its gaps.
class HyperRowLayout
    extends SlottedMultiChildRenderObjectWidget<Enum, RenderBox> {
  /// [words] between [lead] and [end].
  const HyperRowLayout({super.key, this.lead, required this.words, this.end});

  /// What leads the row.
  final Widget? lead;

  /// Its words.
  final Widget words;

  /// What stands at its end.
  final Widget? end;

  @override
  Iterable<Enum> get slots => _Slot.values;

  @override
  Widget? childForSlot(Enum slot) => switch (slot as _Slot) {
    _Slot.lead => lead,
    _Slot.words => words,
    _Slot.end => end,
  };

  @override
  SlottedContainerRenderObjectMixin<Enum, RenderBox> createRenderObject(
    BuildContext context,
  ) => _RenderRow(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderRow).direction = Directionality.of(context);
}

class _RenderRow extends RenderBox
    with SlottedContainerRenderObjectMixin<Enum, RenderBox> {
  _RenderRow(this._direction);

  static const double _gap = 16;
  static const double _under = 4;

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  RenderBox? get _lead => childForSlot(_Slot.lead);
  RenderBox get _words => childForSlot(_Slot.words)!;
  RenderBox? get _end => childForSlot(_Slot.end);

  // In the order they are read.
  @override
  Iterable<RenderBox> get children => [
    ?_lead,
    ?childForSlot(_Slot.words),
    ?_end,
  ];

  // What is drawn of [box], in its own coordinates: a small control is laid
  // out as large as a finger needs.
  static Rect _drawn(RenderBox box) {
    RenderObject? node = box;
    var offset = Offset.zero;
    while (node is RenderObjectWithChildMixin<RenderBox>) {
      if (node is RenderTapTargetPadding) {
        final drawn = node.visibleRect;
        if (drawn != null && !drawn.isEmpty) return drawn.shift(offset);
      }
      final child = node.child;
      if (child?.parentData case final BoxParentData at) offset += at.offset;
      node = child;
    }
    return Offset.zero & box.size;
  }

  // The same size before anything is laid out.
  static Size _drawnDry(RenderBox box, BoxConstraints constraints) {
    RenderObject? node = box;
    while (node is RenderObjectWithChildMixin<RenderBox>) {
      final child = node.child;
      if (node is RenderTapTargetPadding && child != null) {
        return child.getDryLayout(constraints);
      }
      node = child;
    }
    return box.getDryLayout(constraints);
  }

  // Whether the end stands under the words in a row where both have [room].
  bool _stacks(double room, double end) =>
      end > room * 0.4 &&
      _words.getMaxIntrinsicWidth(double.infinity) > room - _gap - end;

  Size _lay(
    BoxConstraints constraints,
    Size Function(RenderBox box, BoxConstraints constraints) lay, {
    void Function(RenderBox box, Offset at)? place,
  }) {
    final lead = _lead, end = _end;
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final leadSize = lead == null ? Size.zero : lay(lead, loose);
    final from = lead == null ? 0.0 : leadSize.width + _gap;
    final bounded = constraints.maxWidth.isFinite;
    final room = math.max(constraints.maxWidth - from, 0.0);
    final endSize = end == null
        ? Size.zero
        : lay(end, BoxConstraints(maxWidth: room));
    final stacked = end != null && bounded && _stacks(room, endSize.width);
    final beside = end == null || stacked ? 0.0 : endSize.width + _gap;
    final own = math.max(room - beside, 0.0);
    final wordsSize = lay(
      _words,
      bounded ? BoxConstraints.tightFor(width: own) : const BoxConstraints(),
    );
    final column = stacked
        ? wordsSize.height + _under + endSize.height
        : wordsSize.height;
    final height = constraints.constrainHeight(
      math.max(leadSize.height, math.max(column, endSize.height)),
    );
    final width = bounded
        ? constraints.maxWidth
        : from + wordsSize.width + beside;
    if (place != null) {
      double x(double start, double width_) =>
          _direction == TextDirection.ltr ? start : width - start - width_;
      double middle(double h) => (height - h) / 2;
      if (lead != null) {
        // Beside a stack it stands on the words.
        final top = stacked
            ? middle(column) + (wordsSize.height - leadSize.height) / 2
            : middle(leadSize.height);
        place(lead, Offset(x(0, leadSize.width), math.max(top, 0)));
      }
      place(_words, Offset(x(from, wordsSize.width), middle(column)));
      if (end != null) {
        place(
          end,
          stacked
              ? Offset(
                  x(from, endSize.width),
                  middle(column) + wordsSize.height + _under,
                )
              : Offset(
                  x(width - endSize.width, endSize.width),
                  middle(endSize.height),
                ),
        );
      }
    }
    return Size(width, height);
  }

  @override
  void performLayout() => size = _lay(
    constraints,
    (box, constraints) {
      box.layout(constraints, parentUsesSize: true);
      return _drawn(box).size;
    },
    place: (box, at) =>
        (box.parentData! as BoxParentData).offset = at - _drawn(box).topLeft,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, _drawnDry);

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _lay(BoxConstraints(maxWidth: width), (box, constraints) {
        final most = box.getMaxIntrinsicWidth(double.infinity);
        final w = constraints.constrainWidth(most);
        return Size(w, box.getMaxIntrinsicHeight(w));
      }).height;

  double _across(double Function(RenderBox box) of) {
    final lead = _lead, end = _end;
    return of(_words) +
        (lead == null ? 0 : of(lead) + _gap) +
        (end == null ? 0 : of(end) + _gap);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _across((box) => box.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _across((box) => box.getMaxIntrinsicWidth(double.infinity));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final at = _words.getDistanceToActualBaseline(baseline);
    return at == null
        ? null
        : at + (_words.parentData! as BoxParentData).offset.dy;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  // The area of a small control goes past the row into the padding round it.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!hitTestChildren(result, position: position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }
}
