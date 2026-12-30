/// Drawing an app's dear pieces once before they are needed:
/// [RawDrawAhead].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'internal/drawn_ahead.dart';

/// Draws [pieces] once each, too faint to be seen, soon after the app's first
/// picture stands, so that the first swipe or the first menu doesn't wait for
/// them. On the web the graphics card is given the program for a blur, a rim
/// or a shadow when one is first drawn, and that takes longer than a frame.
///
/// A design system puts it round its app, below its theme, and builds in
/// [pieces] one of each kind it draws, as large as on a page. It begins once
/// frames come quickly and gives each piece two frames of its own. It draws
/// nothing while a finger or a mouse button is down, a list scrolls or a page
/// comes in, nor in the 40 frames after. Nothing of a piece can be pressed or is
/// heard by a screen reader.
///
/// {@category Shapes & painting}
class RawDrawAhead extends StatefulWidget {
  /// Draws [pieces] over [child].
  const RawDrawAhead({
    super.key,
    this.pieces = const [],
    this.windowPieces = const [],
    this.enabled = kIsWeb && !kDebugMode,
    required this.child,
  });

  /// The app.
  final Widget child;

  /// What is drawn ahead, the dearest first, each filling the app's box in a
  /// faint layer. Read once, as the app starts; [add] takes what turns up
  /// later.
  final List<WidgetBuilder> pieces;

  /// What is drawn right on the window and not in a layer, after [pieces]: the
  /// last step has a program of its own there. Each must be too faint to be
  /// seen by itself.
  final List<WidgetBuilder> windowPieces;

  /// Whether it draws: by default on the web, and not in a debug build.
  /// Elsewhere the programs are ready when the app starts. Read once.
  final bool enabled;

  /// Draws [pieces] and [windowPieces] too, before what is still to come: a
  /// page on a picture has glass of another kind than a plain one. What comes
  /// under the same [id] again is drawn no second time, and nothing is without
  /// a [RawDrawAhead] round [context].
  static void add(
    BuildContext context,
    Object id, {
    List<WidgetBuilder> pieces = const [],
    List<WidgetBuilder> windowPieces = const [],
  }) => context.findAncestorStateOfType<_RawDrawAheadState>()?._add(
    id,
    pieces,
    windowPieces,
  );

  @override
  State<RawDrawAhead> createState() => _RawDrawAheadState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pieces', pieces.length))
      ..add(IntProperty('windowPieces', windowPieces.length, defaultValue: 0))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'));
  }
}

typedef _Piece = ({WidgetBuilder build, bool onWindow});

class _RawDrawAheadState extends State<RawDrawAhead> {
  late final bool _enabled = widget.enabled;

  // What is still to be drawn, and what is drawn now. Each has a state of its
  // own, by its number.
  final List<_Piece> _left = [];
  _Piece? _now;
  int _number = 0;
  final Set<Object> _known = {};

  // It waits until the page itself is drawn: until frames come quickly, or
  // for a second at most.
  Duration _last = Duration.zero;
  int _quick = 0, _waited = 0;

  // Each stays for two frames: the web leaves one out when it is late.
  bool _again = false;

  // Frames it still leaves to a finger and to what moves.
  int _busy = 0;

  // The fingers and mouse buttons that are down, and whether it waits for them.
  final Set<int> _down = {};
  bool _held = false;

  static List<_Piece> _pieces(
    List<WidgetBuilder> pieces,
    List<WidgetBuilder> windowPieces,
  ) => [
    for (final build in pieces) (build: build, onWindow: false),
    for (final build in windowPieces) (build: build, onWindow: true),
  ];

  @override
  void initState() {
    super.initState();
    if (!_enabled) return;
    _left.addAll(_pieces(widget.pieces, widget.windowPieces));
    GestureBinding.instance.pointerRouter.addGlobalRoute(_touched);
    if (_left.isNotEmpty) _next();
  }

  @override
  void dispose() {
    if (_enabled) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_touched);
    }
    super.dispose();
  }

  void _touched(PointerEvent event) {
    if (event is PointerHoverEvent) return;
    _busy = 40;
    if (event is PointerDownEvent) {
      _down.add(event.pointer);
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      _down.remove(event.pointer);
      if (_held && _down.isEmpty) {
        _held = false;
        _next();
      }
    }
    _breakOff();
  }

  // A list that scrolls by itself, a page that comes or goes.
  bool _moves(Notification notification) {
    if (notification is ScrollNotification ||
        notification is NavigationNotification) {
      _busy = 40;
    }
    return false;
  }

  // The piece that is broken off is drawn again later.
  void _breakOff() {
    if (_now case final now?) {
      setState(() => _now = null);
      _left.insert(0, now);
      _again = false;
    }
  }

  void _add(
    Object id,
    List<WidgetBuilder> pieces,
    List<WidgetBuilder> windowPieces,
  ) {
    if (!_enabled || !_known.add(id)) return;
    final idle = _left.isEmpty && _now == null;
    _left.insertAll(0, _pieces(pieces, windowPieces));
    if (!idle || _left.isEmpty) return;
    _waited = 0;
    _next();
  }

  void _next() => SchedulerBinding.instance
    ..addPostFrameCallback((_) {
      if (mounted) _step();
    })
    ..scheduleFrame();

  void _step() {
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    _quick = now - _last < const Duration(milliseconds: 40) ? _quick + 1 : 0;
    _last = now;
    if (_down.isNotEmpty) {
      _held = true;
      return;
    }
    if (_busy > 0) {
      _busy--;
      _breakOff();
      return _next();
    }
    if (_now == null && _quick < 4 && _waited++ < 60) return _next();
    if (_now != null && !_again) {
      _again = true;
      return _next();
    }
    _again = false;
    setState(() {
      _number++;
      _now = _left.isEmpty ? null : _left.removeAt(0);
    });
    if (_now != null) _next();
  }

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topLeft,
    fit: StackFit.passthrough,
    children: [
      NotificationListener<Notification>(
        onNotification: _enabled ? _moves : null,
        child: widget.child,
      ),
      if (_now case (:final build, :final onWindow))
        Positioned.fill(
          key: ValueKey(_number),
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: DrawnAhead(
                child: onWindow
                    ? Builder(builder: build)
                    : Opacity(
                        opacity: 1 / 255,
                        child: Builder(builder: build),
                      ),
              ),
            ),
          ),
        ),
    ],
  );
}
