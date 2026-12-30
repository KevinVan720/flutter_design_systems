import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

enum _Slot { name, value }

/// The room between a name in its column and what is beside it. Not exported.
const double weNameGap = 8;

/// A field's name and its value beside it; over it, where the value has no room
/// on one line there. Not exported.
class WeNameBeside
    extends SlottedMultiChildRenderObjectWidget<Enum, RenderBox> {
  /// [value] behind [name].
  const WeNameBeside({
    super.key,
    required this.column,
    required this.lead,
    required this.top,
    required this.beside,
    required this.tuck,
    required this.name,
    required this.value,
  });

  /// How wide the names of a form are.
  final double column;

  /// Where [name] begins.
  final double lead;

  /// The room over [name] when it is over [value].
  final double top;

  /// The room over and under [name] when it is beside [value].
  final double beside;

  /// How far [value] then comes up into its own room.
  final double tuck;

  /// The name.
  final Widget name;

  /// The value.
  final Widget value;

  @override
  Iterable<Enum> get slots => _Slot.values;

  @override
  Widget childForSlot(Enum slot) => switch (slot as _Slot) {
    _Slot.name => name,
    _Slot.value => value,
  };

  @override
  SlottedContainerRenderObjectMixin<Enum, RenderBox> createRenderObject(
    BuildContext context,
  ) =>
      _RenderNamed(column, lead, top, beside, tuck, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderNamed).set(
        column,
        lead,
        top,
        beside,
        tuck,
        Directionality.of(context),
      );
}

class _RenderNamed extends RenderBox
    with SlottedContainerRenderObjectMixin<Enum, RenderBox> {
  _RenderNamed(
    this._column,
    this._lead,
    this._top,
    this._beside,
    this._tuck,
    this._direction,
  );

  double _column, _lead, _top, _beside, _tuck;
  TextDirection _direction;

  void set(
    double column,
    double lead,
    double top,
    double beside,
    double tuck,
    TextDirection direction,
  ) {
    if (column == _column &&
        lead == _lead &&
        top == _top &&
        beside == _beside &&
        tuck == _tuck &&
        direction == _direction) {
      return;
    }
    _column = column;
    _lead = lead;
    _top = top;
    _beside = beside;
    _tuck = tuck;
    _direction = direction;
    markNeedsLayout();
  }

  RenderBox get _name => childForSlot(_Slot.name)!;
  RenderBox get _value => childForSlot(_Slot.value)!;

  // In the order they are read.
  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_Slot.name),
    ?childForSlot(_Slot.value),
  ];

  Size _lay(
    BoxConstraints constraints,
    Size Function(RenderBox box, BoxConstraints constraints) lay, {
    void Function(RenderBox box, Offset at)? place,
  }) {
    final whole = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    final beside = math.max(whole - _column, 0.0);
    final over = _value.getMaxIntrinsicWidth(double.infinity) > beside;
    final name = lay(
      _name,
      // Beside [value] it ends just before the first word of that.
      BoxConstraints(
        maxWidth: over ? math.max(whole - _lead, 0) : _column - weNameGap,
      ),
    );
    final value = lay(
      _value,
      BoxConstraints.tightFor(width: over ? whole : beside),
    );
    final down = _top + name.height - _tuck;
    final height = constraints.constrainHeight(
      over
          ? down + value.height
          : math.max(name.height + 2 * _beside, value.height),
    );
    if (place != null) {
      double x(double start, double width) =>
          _direction == TextDirection.ltr ? start : whole - start - width;
      place(
        _name,
        Offset(x(_lead, name.width), over ? _top : (height - name.height) / 2),
      );
      place(
        _value,
        over
            ? Offset(0, down)
            : Offset(x(_column, beside), (height - value.height) / 2),
      );
    }
    return Size(whole, height);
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
        final wide = constraints.constrainWidth(
          box.getMaxIntrinsicWidth(double.infinity),
        );
        return Size(wide, box.getMaxIntrinsicHeight(wide));
      }).height;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _lead + _name.getMinIntrinsicWidth(double.infinity),
    _value.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _column + _value.getMaxIntrinsicWidth(double.infinity);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final at = _value.getDistanceToActualBaseline(baseline);
    return at == null
        ? null
        : at + (_value.parentData! as BoxParentData).offset.dy;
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

  // What is typed or pressed lies over the name's room.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_value, _name]) {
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
