/// A list that stays at its newest row until its reader looks elsewhere, with
/// a way back.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';

/// What a [RawFollowEnd]'s builder draws from.
///
/// {@category Scrolling}
@immutable
class RawFollowEndDetails {
  /// A followed list's details; the part makes them.
  const RawFollowEndDetails({
    required this.isFollowing,
    required this.alignment,
    required this.toEnd,
  });

  /// Whether the list stays at its end as rows come in. Once it is false the
  /// way back shows.
  final bool isFollowing;

  /// Where the way back stands over the list: [RawFollowEnd.alignment], in the
  /// reader's direction.
  final Alignment alignment;

  /// Goes back to the end and follows again.
  final VoidCallback toEnd;
}

/// Draws a [RawFollowEnd]: [child], the list, with the way back over it.
///
/// {@category Scrolling}
typedef RawFollowEndBuilder = Widget Function(
  BuildContext context,
  RawFollowEndDetails details,
  Widget child,
);

/// Keeps a list at its end while content comes in there (a chat, a log, a
/// live feed), and leaves it alone once its reader looks elsewhere.
///
/// [child] is any vertical scroll view on [controller], its newest row last
/// (not a `reverse`d one). It starts at its end.
///
/// ## Following
///
/// While it follows, what is added is brought into view on [motion], and
/// faster than that once the end is about a line ahead: the newest line stays
/// in view however much comes at once. The
/// reader lets go of the end with the wheel, a finger, a key, the scroll bar,
/// or by dragging over the text with a mouse; what comes in then moves
/// nothing on the screen. A finger that rests on the list holds it still.
/// Back at the end, or by [RawFollowEndDetails.toEnd], it follows again.
/// [onFollowingChanged] tells each change, to count the rows that came since.
///
/// Under Reduce Motion the list stands at its new end at once.
///
/// ## Keeping a row in view
///
/// A long answer is read from its start. With [keepInView], the key of the
/// question it answers, the list follows until that row is at the top of the
/// view, inside the list's padding, and stands still from there: it no longer
/// follows, and the way back shows. [RawFollowEndDetails.toEnd] goes on to the
/// end and stays there. The next question's key follows anew, wherever the
/// reader is.
///
/// ## Screen reader
///
/// It says nothing of its own. A screen reader moves through the list with
/// its own cursor, which scrolls it, and so lets go of the end.
///
/// ```dart
/// RawFollowEnd(
///   controller: scroll,
///   builder: (context, details, child) => Column(
///     children: [
///       Expanded(child: child),
///       if (!details.isFollowing)
///         GestureDetector(onTap: details.toEnd, child: const Text('Newest')),
///     ],
///   ),
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
///
/// {@category Scrolling}
class RawFollowEnd extends StatefulWidget {
  /// Follows the end of [child], scrolled by [controller].
  const RawFollowEnd({
    super.key,
    required this.controller,
    required this.builder,
    required this.child,
    this.keepInView,
    this.alignment = Alignment.bottomCenter,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 300),
    this.onFollowingChanged,
  });

  /// The controller [child] scrolls on.
  final ScrollController controller;

  /// Draws the list and the way back.
  final RawFollowEndBuilder builder;

  /// The key of the row that following doesn't push out of the view: the last
  /// question of a chat, not a log's or a feed's row. The list lets go of its
  /// end for it once part of a row below is hidden; the list's own padding under
  /// its last row is none. Null: the list always follows its end.
  final GlobalKey? keepInView;

  /// Where the way back stands over the list, for [builder] to put it there
  /// ([RawFollowEndDetails.alignment]). At [AlignmentDirectional.bottomEnd] it
  /// leaves the middle free, for rows with buttons of their own.
  final AlignmentGeometry alignment;

  /// How new content is brought into view, on a spring
  /// ([RawMotionPolicy.springOf]); [RawMotion.none] goes there at once.
  final RawMotion motion;

  /// Told when the list lets go of its end, and when it follows again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The scroll view.
  final Widget child;

  @override
  State<RawFollowEnd> createState() => _RawFollowEndState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(ObjectFlagProperty<RawFollowEndBuilder>.has('builder', builder))
      ..add(
        DiagnosticsProperty<GlobalKey>(
          'keepInView',
          keepInView,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.bottomCenter,
        ),
      )
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onFollowingChanged',
          onFollowingChanged,
        ),
      );
  }
}

class _RawFollowEndState extends State<RawFollowEnd>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);

  // The last tick, and how fast the spring goes.
  Duration _last = Duration.zero;
  double _speed = 0;

  // Whether it travels back from where the reader was, at its own pace.
  bool _returning = false;

  bool _following = true;

  // Whether the reader went on past the row to keep in view, and whether the
  // list let go of its end for that row, not for its reader.
  bool _past = false;
  bool _held = false;

  // Whether the list has been brought to its end for the first time.
  bool _settled = false;

  // Whether this part scrolls the list now, not its reader.
  bool _scrolling = false;

  // The pointers down on the list, where the mouse went down, and whether it
  // has been dragged since (text selected).
  final Set<int> _pointers = {};
  Offset? _pressedAt;
  bool _dragged = false;

  // How far the list scrolls, and, for a few frames after it became shorter,
  // from where to where ([_isEcho]).
  double? _extent;
  (double from, double to)? _shrunk;
  int _shrunkFrames = 0;

  // Close enough to the end to follow it again.
  static const double _near = 24;

  // How far the end may run ahead of the spring, about half a line, and the
  // time in which what is beyond that shrinks to a third.
  static const double _slack = 12;
  static const double _catchUp = 0.025;

  ScrollPosition? get _position =>
      widget.controller.hasClients ? widget.controller.position : null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
  }

  @override
  void didUpdateWidget(RawFollowEnd oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.keepInView == oldWidget.keepInView) return;
    _past = false;
    if (widget.keepInView == null) return;
    _dragged = false;
    _returning = true;
    _setFollowing(true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _setFollowing(bool following) {
    _held = false;
    if (following == _following) return;
    setState(() => _following = following);
    // The app may build again: not in the middle of a scroll or a layout.
    scheduleMicrotask(() {
      if (mounted) widget.onFollowingChanged?.call(_following);
    });
  }

  void _jump(ScrollPosition position, double to) {
    _scrolling = true;
    position.jumpTo(to);
    _scrolling = false;
  }

  // Where following takes the list: to its end, or as far as the row to keep in
  // view stays there.
  double _goalOf(ScrollPosition position) {
    final end = position.maxScrollExtent;
    final row = _past
        ? null
        : widget.keepInView?.currentContext?.findRenderObject();
    final view = RenderAbstractViewport.maybeOf(row);
    if (row == null || view == null) return end;
    var top = view.getOffsetToReveal(row, 0).offset;
    // Inside the list's padding: a bar may stand over it.
    for (var up = row.parent; up != null && up != view; up = up.parent) {
      if (up is RenderSliverEdgeInsetsPadding) {
        top -= up.resolvedPadding?.top ?? 0;
      } else if (up is RenderPadding && up.parent == view) {
        top -= up.padding.resolve(up.textDirection).top;
      }
    }
    return clampDouble(top, position.minScrollExtent, end);
  }

  // How much of the rows is hidden below the view: the list's own padding under
  // its last row hides nothing.
  double _hiddenBelow(ScrollMetrics metrics) {
    final RenderObject? view = RenderAbstractViewport.maybeOf(
      widget.keepInView?.currentContext?.findRenderObject(),
    );
    RenderObject? last = switch (view) {
      RenderViewportBase(:final lastChild) => lastChild,
      RenderObjectWithChildMixin<RenderBox>(:final child) => child,
      _ => null,
    };
    var padding = 0.0;
    if (last is RenderPadding) {
      padding = last.padding.resolve(last.textDirection).bottom;
    }
    while (last is RenderSliverEdgeInsetsPadding) {
      padding += last.resolvedPadding?.bottom ?? 0;
      last = last.child;
    }
    return metrics.extentAfter - padding;
  }

  // There, with more of the rows below the view, it lets go of the end.
  void _arrive(ScrollPosition position) {
    if (_hiddenBelow(position) < _near) return;
    _setFollowing(false);
    _held = true;
  }

  // A frame on the way to the end, wherever that is by now: rows may come in
  // on every frame, and nothing starts anew for them.
  void _tick(Duration elapsed) {
    final position = _position;
    if (position == null || !_following) return _stop();
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final goal = _goalOf(position);
    final policy = RawMotionPolicy.of(context);
    if (policy.reduceMotion) {
      _stop();
      _jump(position, goal);
      return _arrive(position);
    }
    final spring = SpringSimulation(
      policy.springOf(widget.motion),
      position.pixels,
      goal,
      _speed,
    );
    _speed = spring.dx(seconds);
    var left = goal - spring.x(seconds);
    if (left <= _near * 2 || elapsed > const Duration(milliseconds: 600)) {
      _returning = false;
    }
    if (!_returning && left > _slack) {
      left = _slack + (left - _slack) * math.exp(-seconds / _catchUp);
    }
    final there = left < 0.5 && (left <= 0 || _speed.abs() < 8);
    if (there) {
      _stop();
      left = 0;
    }
    _jump(position, math.max(position.minScrollExtent, goal - left));
    if (there) _arrive(position);
  }

  void _stop() {
    _ticker.stop();
    _returning = false;
  }

  // Brings the end into view, if the reader is there.
  void _follow() {
    final position = _position;
    if (!mounted || position == null || !position.hasContentDimensions) return;
    if (!_following || _pointers.isNotEmpty) return;
    final goal = _goalOf(position);
    final left = goal - position.pixels;
    if (left.abs() < 0.5) {
      _settled = true;
      return _arrive(position);
    }
    if (_dragged) {
      _dragged = false;
      _setFollowing(false);
      return;
    }
    final policy = RawMotionPolicy.of(context);
    if (!_settled ||
        left < 0 ||
        policy.reduceMotion ||
        widget.motion == RawMotion.none) {
      _settled = true;
      _stop();
      _jump(position, goal);
      return _arrive(position);
    }
    if (_ticker.isActive) return;
    // From far off the last screenful alone is travelled.
    if (left > position.viewportDimension) {
      _jump(position, goal - position.viewportDimension);
    }
    _speed = 0;
    _last = Duration.zero;
    _ticker.start();
  }

  void _toEnd() {
    _past = true;
    _dragged = false;
    _returning = true;
    _setFollowing(true);
    _follow();
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _measure(notification.metrics.maxScrollExtent);
      // What was below is gone: the reader is at the end again.
      if (_held && _hiddenBelow(notification.metrics) < _near) {
        _setFollowing(true);
      }
      _follow();
    }
    return false;
  }

  // Notes from where to where the list became shorter.
  void _measure(double extent) {
    final before = _extent;
    _extent = extent;
    if (before == null || extent >= before) return;
    final waiting = _shrunk != null;
    _shrunk = (_shrunk?.$1 ?? before, extent);
    _shrunkFrames = 4;
    if (!waiting) WidgetsBinding.instance.addPostFrameCallback(_forget);
  }

  void _forget(Duration _) {
    if (--_shrunkFrames > 0) {
      WidgetsBinding.instance.addPostFrameCallback(_forget);
    } else {
      _shrunk = null;
    }
  }

  // For a screen reader the browser scrolls an element of its own, in whole
  // pixels. When the list becomes shorter the browser moves that element to
  // the new end and reports it as a scroll, a frame late: the end is
  // elsewhere by then, and nobody scrolled.
  bool _isEcho(ScrollMetrics metrics) {
    final shrunk = _shrunk;
    if (shrunk == null || !_following || _pointers.isNotEmpty) return false;
    if (!SemanticsBinding.instance.semanticsEnabled) return false;
    final (from, to) = shrunk;
    return metrics.pixels > to - 1.5 && metrics.pixels < from + 1.5;
  }

  bool _onScroll(ScrollNotification notification) {
    if (_scrolling ||
        notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification is ScrollUpdateNotification) {
      if (_isEcho(notification.metrics)) {
        // Nor does it spring back from past its end.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_following) return;
          final position = _position;
          if (position != null && !_ticker.isActive) {
            _jump(
              position,
              math.min(position.pixels, position.maxScrollExtent),
            );
          }
          _follow();
        });
        return false;
      }
      _stop();
      _dragged = false;
      final delta = notification.scrollDelta ?? 0;
      final follows = delta > 0
          ? _hiddenBelow(notification.metrics) <= _near
          : notification.metrics.extentAfter <= 1;
      final position = _position;
      if (follows && position != null) {
        _past = _past || position.pixels > _goalOf(position) + 1;
      }
      _setFollowing(follows);
    }
    return false;
  }

  void _onDown(PointerDownEvent event) {
    _pointers.add(event.pointer);
    _pressedAt = event.kind == PointerDeviceKind.mouse ? event.position : null;
    _dragged = false;
    _stop();
  }

  void _onMove(PointerMoveEvent event) {
    final from = _pressedAt;
    if (from != null && (event.position - from).distance > kTouchSlop) {
      _dragged = true;
    }
  }

  void _onUp(PointerEvent event) {
    _pointers.remove(event.pointer);
    _pressedAt = null;
    if (_pointers.isEmpty) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _follow())
        ..ensureVisualUpdate();
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    RawFollowEndDetails(
      isFollowing: _following,
      alignment: widget.alignment.resolve(Directionality.maybeOf(context)),
      toEnd: _toEnd,
    ),
    Listener(
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
      ),
    ),
  );
}
