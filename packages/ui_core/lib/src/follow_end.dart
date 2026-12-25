/// A list that stays at its newest row until its reader looks elsewhere, with
/// a way back.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';

/// What a [RawFollowEnd]'s builder draws from.
///
/// {@category Scrolling}
@immutable
class RawFollowEndDetails {
  /// A followed list's details; the part makes them.
  const RawFollowEndDetails({required this.isFollowing, required this.toEnd});

  /// Whether the list stays at its end as rows come in. Once it is false the
  /// way back shows.
  final bool isFollowing;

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
/// While it follows, what is added is brought into view on [motion]. The
/// reader lets go of the end with the wheel, a finger, a key, the scroll bar,
/// or by dragging over the text with a mouse; what comes in then moves
/// nothing on the screen. A finger that rests on the list holds it still.
/// Back at the end, or by [RawFollowEndDetails.toEnd], it follows again.
/// [onFollowingChanged] tells each change, to count the rows that came since.
///
/// Under Reduce Motion the list stands at its new end at once.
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
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 300),
    this.onFollowingChanged,
  });

  /// The controller [child] scrolls on.
  final ScrollController controller;

  /// Draws the list and the way back.
  final RawFollowEndBuilder builder;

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
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  )..addListener(_scroll);

  bool _following = true;

  // Whether the list has been brought to its end for the first time.
  bool _settled = false;

  // Whether this part scrolls the list now, not its reader.
  bool _scrolling = false;

  // The pointers down on the list, where the mouse went down, and whether it
  // has been dragged since (text selected).
  final Set<int> _pointers = {};
  Offset? _pressedAt;
  bool _dragged = false;

  // Close enough to the end to follow it again.
  static const double _near = 24;

  ScrollPosition? get _position =>
      widget.controller.hasClients ? widget.controller.position : null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _setFollowing(bool following) {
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

  // A frame on the way to the end.
  void _scroll() {
    final position = _position;
    if (position == null || !_following) return;
    _jump(
      position,
      _offset.value.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  // Brings the end into view, if the reader is there.
  void _follow() {
    final position = _position;
    if (!mounted || position == null || !position.hasContentDimensions) return;
    if (!_following || _pointers.isNotEmpty) return;
    final end = position.maxScrollExtent;
    final left = end - position.pixels;
    if (left.abs() < 0.5) {
      _settled = true;
      return;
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
      _offset.stop();
      _jump(position, end);
      return;
    }
    // From far off the last screenful alone is travelled.
    final from = left > position.viewportDimension
        ? end - position.viewportDimension
        : position.pixels;
    final velocity = _offset.isAnimating ? _offset.velocity : 0.0;
    _offset.animateWith(
      rawSpringSimulation(
        policy.springOf(widget.motion),
        from: from,
        to: end,
        velocity: velocity,
        tolerance: const Tolerance(distance: 0.5, velocity: 8),
      ),
    );
  }

  void _toEnd() {
    _dragged = false;
    _setFollowing(true);
    _follow();
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _follow();
    }
    return false;
  }

  bool _onScroll(ScrollNotification notification) {
    if (_scrolling ||
        notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification is ScrollUpdateNotification) {
      _offset.stop();
      _dragged = false;
      final left = notification.metrics.extentAfter;
      final delta = notification.scrollDelta ?? 0;
      _setFollowing(left <= (delta > 0 ? _near : 1));
    }
    return false;
  }

  void _onDown(PointerDownEvent event) {
    _pointers.add(event.pointer);
    _pressedAt = event.kind == PointerDeviceKind.mouse ? event.position : null;
    _dragged = false;
    _offset.stop();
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
    RawFollowEndDetails(isFollowing: _following, toEnd: _toEnd),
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
