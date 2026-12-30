/// Moves a bottom sheet when its content is scrolled. Inside ui_core; not
/// exported.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A sheet that moves with the drags of the scroll view in it.
abstract interface class SheetDragTarget {
  /// Whether the sheet can move up.
  bool get canGrow;

  /// Whether the sheet has its largest size.
  bool get atLargest;

  /// Called when a drag starts to move the sheet.
  void dragStart();

  /// Moves the sheet by [dy], where positive is down, and returns what is left
  /// to scroll the content. With [stretch] the sheet can be pulled a little
  /// past its largest size.
  double dragUpdate(double dy, {bool stretch = true});

  /// Called when the drag ends, with the speed; positive is down.
  void dragEnd(double velocity);

  /// Called when the scroll view is removed during a drag.
  void dragAbandon();
}

/// The controller for the scroll view in a sheet.
class SheetScrollController extends ScrollController {
  /// A controller that moves [target].
  SheetScrollController(this.target, {super.debugLabel});

  /// The sheet.
  final SheetDragTarget target;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => SheetScrollPosition(
    target: target,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

/// A scroll position that first moves the sheet: up to its largest size before
/// the content scrolls, and down when the content is at its top.
class SheetScrollPosition extends ScrollPositionWithSingleContext {
  /// A position that moves [target].
  SheetScrollPosition({
    required this.target,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  /// The sheet.
  final SheetDragTarget target;

  bool _moving = false;

  bool get _atTop => pixels <= minScrollExtent;

  // As DraggableScrollableSheet's position: with the content at its top the
  // sheet takes the drag, but a drag up at its largest size, which scrolls
  // the content; scrolled, the content takes it, down to its top, and the
  // sheet the rest.
  @override
  void applyUserOffset(double delta) {
    // delta > 0: the finger moves down.
    if (delta > 0 && !_atTop) {
      final scroll = math.min(delta, pixels - minScrollExtent);
      super.applyUserOffset(scroll);
      delta -= scroll;
      if (delta <= 0 || !_atTop) return;
    }
    if (!_atTop || (delta < 0 && !target.canGrow)) {
      super.applyUserOffset(delta);
      return;
    }
    if (!_moving) {
      _moving = true;
      target.dragStart();
    }
    final left = target.dragUpdate(delta, stretch: false);
    if (left < 0) super.applyUserOffset(left);
  }

  @override
  void goBallistic(double velocity) {
    if (!_moving) {
      super.goBallistic(velocity);
      return;
    }
    _moving = false;
    // velocity > 0: the content would scroll on, the finger flung up.
    final contentFlings =
        (velocity > 0 && target.atLargest) || (velocity < 0 && !_atTop);
    if (contentFlings) {
      target.dragEnd(0);
      super.goBallistic(velocity);
    } else {
      target.dragEnd(-velocity);
      super.goBallistic(0);
    }
  }

  @override
  void dispose() {
    if (_moving) {
      _moving = false;
      target.dragAbandon();
    }
    super.dispose();
  }
}
