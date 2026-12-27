import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

enum _Slot { lead, words, end }

/// A row of what leads it, its words and what stands at its end; where the
/// words and the end have no room side by side (large text, a narrow list),
/// the end goes under the words. Not exported.
class OneRowLayout
    extends SlottedMultiChildRenderObjectWidget<Enum, RenderBox> {
  /// [words] between [lead] and [end].
  const OneRowLayout({
    super.key,
    this.lead,
    required this.words,
    this.end,
    this.gap = 16,
    this.room = 0,
    this.leadWidth,
  });

  /// What leads the row.
  final Widget? lead;

  /// Its words.
  final Widget words;

  /// What stands at its end.
  final Widget? end;

  /// The room after [lead].
  final double gap;

  /// The room over and under the words. A control beside them has a target
  /// higher than what it shows and may reach into it.
  final double room;

  /// How wide [lead] counts as, in the middle of a wider one: a control's
  /// target reaches past what it shows. As wide as it is when null.
  final double? leadWidth;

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
  ) => _RenderRow(Directionality.of(context), gap, room, leadWidth);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderRow)
        ..direction = Directionality.of(context)
        ..gap = gap
        ..room = room
        ..leadWidth = leadWidth;
}

class _RenderRow extends RenderBox
    with SlottedContainerRenderObjectMixin<Enum, RenderBox> {
  _RenderRow(this._direction, this._leadGap, this._room, this._leadWidth);

  static const double _gap = 12;
  static const double _under = 4;

  // The least room over and under what is not words.
  static const double _least = 2;

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  double _leadGap;
  set gap(double value) {
    if (value == _leadGap) return;
    _leadGap = value;
    markNeedsLayout();
  }

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  double? _leadWidth;
  set leadWidth(double? value) {
    if (value == _leadWidth) return;
    _leadWidth = value;
    markNeedsLayout();
  }

  // How far a lead of [width] reaches past its place on each side.
  double _past(double width) => math.max(0, width - (_leadWidth ?? width)) / 2;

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
    final past = _past(leadSize.width);
    final from = lead == null ? 0.0 : leadSize.width - 2 * past + _leadGap;
    final least = math.min(_room, _least);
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
      math.max(
        column + 2 * _room,
        math.max(leadSize.height, endSize.height) + 2 * least,
      ),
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
        place(lead, Offset(x(-past, leadSize.width), math.max(top, 0)));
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
  void performLayout() => size = _lay(constraints, (box, constraints) {
    box.layout(constraints, parentUsesSize: true);
    return box.size;
  }, place: (box, at) => (box.parentData! as BoxParentData).offset = at);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, (box, constraints) => box.getDryLayout(constraints));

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
        (lead == null ? 0 : of(lead) - 2 * _past(of(lead)) + _leadGap) +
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

  // The lead's target reaches past the row's own start.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final lead = _lead;
    if (lead == null || _past(lead.size.width) == 0) return false;
    final at = position - (lead.parentData! as BoxParentData).offset;
    if (!lead.size.contains(at) ||
        !hitTestChildren(result, position: position)) {
      return false;
    }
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
