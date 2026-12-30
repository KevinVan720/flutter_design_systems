/// Lets the back button or back gesture close an open surface and not the page.
/// Inside ui_core; not exported.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Keeps a route from being popped while a surface in it is open: going back
/// calls [onBack] instead.
///
/// If more than one is open, only the last one closes. Android's back gesture
/// starts with a press beside the surface, which already closes it;
/// [pressedBeside] makes sure that the same gesture doesn't also close the
/// page.
class RawBackHold extends PopEntry<Object?> {
  /// Calls [onBack] when the user goes back.
  RawBackHold(this.onBack);

  /// Closes the surface.
  final VoidCallback onBack;

  ModalRoute<Object?>? _route;

  // Every hold, in the order taken.
  static final List<RawBackHold> _held = [];

  // The press beside the surface, while it may still turn into a back.
  _BackPress? _press;

  // The surface is closed, and the back of the press that closed it is still
  // to come.
  bool _lingers = false;

  // The route that let go of this in the event now going out.
  ModalRoute<Object?>? _left;

  /// Whether it is held for an open surface.
  bool get isHeld => _route != null && !_lingers;

  /// Starts to hold [route]; null releases it.
  void hold(ModalRoute<Object?>? route) {
    if (route == null) return release();
    if (identical(route, _route) && !_lingers) return;
    _letGo();
    _press = null;
    _take(route);
  }

  /// Lets the route be popped again.
  void release() {
    final route = _route;
    if (route == null || _lingers) return;
    if (_press?.isOver ?? true) {
      _letGo();
      _left = route;
      scheduleMicrotask(() => _left = null);
    } else {
      _lingers = true;
    }
  }

  /// Call this for a press beside the surface.
  void pressedBeside(PointerDownEvent event) {
    // Elsewhere no back follows a press, and none follows a mouse's.
    if (defaultTargetPlatform != TargetPlatform.android ||
        event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.trackpad) {
      return;
    }
    final left = _left;
    if (_route == null && left == null) return;
    (_press = _BackPress.of(event)).holds.add(this);
    if (_route == null) {
      // Closed already, by what heard the press first (a menubar).
      _take(left!);
      _lingers = true;
    }
  }

  void _take(ModalRoute<Object?> route) {
    route.registerPopEntry(this);
    _route = route;
    _held.add(this);
  }

  void _letGo() {
    _route?.unregisterPopEntry(this);
    _route = null;
    _lingers = false;
    _held.remove(this);
  }

  @override
  ValueListenable<bool> get canPopNotifier => const _Refuses();

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    final route = _route;
    if (didPop || route == null) return;
    final innermost = _held.lastWhere((h) => identical(h._route, route));
    if (!identical(innermost, this)) return;
    // After every hold has heard it: closed at once, the next one in would be
    // taken for the innermost meanwhile, and the route's holds would change
    // while it reads them.
    scheduleMicrotask(() {
      if (!identical(_route, route)) return;
      // The back of a press that closed a surface already has done its work.
      final closed = _lingers;
      _BackPress._last?.end();
      if (!closed) onBack();
    });
  }
}

// A finger beside open surfaces on Android. It is over as the finger goes up.
// Android takes the finger away as soon as it knows a swipe back: then it is
// over with the back, or with the next press where the swipe was given up.
class _BackPress {
  _BackPress._(PointerDownEvent event)
    : pointer = event.pointer,
      _fromSide = _isAtSide(event) {
    GestureBinding.instance.pointerRouter.addRoute(pointer, _follow);
  }

  // The press [event] starts, one for every surface that hears it.
  factory _BackPress.of(PointerDownEvent event) {
    final last = _last;
    if (last != null && !last.isOver && last.pointer == event.pointer) {
      return last;
    }
    last?.end();
    return _last = _BackPress._(event);
  }

  static _BackPress? _last;

  final int pointer;
  final bool _fromSide;
  final Set<RawBackHold> holds = {};
  bool isOver = false;
  bool _taken = false;

  // Where Android's swipes back start: its own measure, or the widest one a
  // phone can be set to where it says none.
  static bool _isAtSide(PointerDownEvent event) {
    final view = WidgetsBinding.instance.platformDispatcher.view(
      id: event.viewId,
    );
    if (view == null) return false;
    final ratio = view.devicePixelRatio;
    final insets = view.systemGestureInsets;
    final x = event.position.dx;
    return x <= math.max(48, insets.left / ratio) ||
        x >=
            view.physicalSize.width / ratio -
                math.max(48, insets.right / ratio);
  }

  void _follow(PointerEvent event) {
    if (event is PointerUpEvent) {
      end();
    } else if (event is PointerCancelEvent) {
      if (!_fromSide) return end();
      _taken = true;
      GestureBinding.instance.pointerRouter
        ..removeRoute(pointer, _follow)
        ..addGlobalRoute(_awaitNext);
    }
  }

  void _awaitNext(PointerEvent event) {
    if (event is PointerDownEvent) end();
  }

  // Lets go of the surfaces it closed.
  void end() {
    if (isOver) return;
    isOver = true;
    if (identical(_last, this)) _last = null;
    final router = GestureBinding.instance.pointerRouter;
    _taken
        ? router.removeGlobalRoute(_awaitNext)
        : router.removeRoute(pointer, _follow);
    for (final hold in holds) {
      if (hold._lingers && identical(hold._press, this)) hold._letGo();
    }
    // Android hears in a frame's end who takes its next back.
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}

// A route's pop, refused for as long as it is held.
class _Refuses implements ValueListenable<bool> {
  const _Refuses();

  @override
  bool get value => false;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}
