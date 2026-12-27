// Drags that know when they are the picker's and not the page's.
import 'dart:ui' show Size;

import 'package:flutter/gestures.dart';

/// A drag in any direction that is the part's from the press on, in a page
/// that scrolls too: a colour area, which goes up and down as well as across.
class PressPanRecognizer extends PanGestureRecognizer {
  /// A drag for [debugOwner].
  PressPanRecognizer({super.debugOwner});

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  String get debugDescription => 'press pan';
}

/// A drag round a ring: the part's as soon as it goes along the ring, so the
/// page keeps a drag from the middle, or across the ring's top. A mouse has no
/// page to drag: with one it is the part's from the press on.
class RingPanRecognizer extends PanGestureRecognizer {
  /// A drag for [debugOwner].
  RingPanRecognizer({super.debugOwner});

  /// The size of the box the ring fills.
  Size size = Size.zero;

  Offset? _from;
  Offset _at = Offset.zero;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _from = _at = event.localPosition;
    super.addAllowedPointer(event);
    if (event.kind == PointerDeviceKind.mouse) {
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) _at = event.localPosition;
    super.handleEvent(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _from = null;
    super.didStopTrackingLastPointer(pointer);
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) =>
      _goesRound(pointerDeviceKind) ||
      super.hasSufficientGlobalDistanceToAccept(
        pointerDeviceKind,
        deviceTouchSlop,
      );

  bool _goesRound(PointerDeviceKind kind) {
    final from = _from;
    if (from == null) return false;
    final way = _at - from;
    if (way.distance <= computeHitSlop(kind, gestureSettings)) return false;
    final spoke = from - size.center(Offset.zero);
    if (spoke.distance < size.shortestSide / 4) return false;
    final along = (way.dy * spoke.dx - way.dx * spoke.dy).abs();
    final across = (way.dx * spoke.dx + way.dy * spoke.dy).abs();
    return along > across;
  }

  @override
  String get debugDescription => 'ring pan';
}
