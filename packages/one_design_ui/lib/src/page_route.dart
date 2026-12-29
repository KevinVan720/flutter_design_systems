import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show PredictiveBackEvent, SwipeEdge;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face/glow.dart';
import 'theme/motion.dart';
import 'theme/theme.dart';

/// A page of a [OneApp]: it comes in from the end of the line over the one
/// before it, which moves a little aside and gets darker.
///
/// A finger that pulls from an edge of the screen makes the page smaller and
/// takes it back, and so does Android's own back gesture. On an iPhone the page
/// goes with the finger, from the edge it came in at.
///
/// [OnePageRoute.fade] is for a page that belongs to the one under it, as a
/// search does to the list it looks through.
///
/// ```dart
/// Navigator.push(
///   context,
///   OnePageRoute<void>(builder: (context) => const TaskDetails()),
/// );
/// ```
///
/// {@category App}
class OnePageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A page built by [builder].
  OnePageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
    this.maintainState = true,
  }) : fades = false;

  /// A page that comes in where it stands, through the one before it, which
  /// doesn't move.
  OnePageRoute.fade({
    required this.builder,
    super.settings,
    super.allowSnapshotting,
    super.requestFocus,
    this.maintainState = true,
  }) : fades = true;

  /// Builds the page.
  final WidgetBuilder builder;

  /// Whether it comes in where it stands, and not from the side.
  final bool fades;

  @override
  final bool maintainState;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get motionDuration => fades ? OneMotion.pageFade : OneMotion.page;

  @override
  Duration get reverseMotionDuration =>
      fades ? OneMotion.pageFade : OneMotion.pageBack;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is PageRoute &&
      !nextRoute.fullscreenDialog &&
      !(nextRoute is OnePageRoute && nextRoute.fades);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = ColoredBox(
      color: OneTheme.of(context).colors.page,
      child: OneGlowGround(glow: null, child: child),
    );
    return _BackSwipe<T>(
      route: this,
      builder: (context, peel, follows) {
        final held = navigator?.userGestureInProgress ?? false;
        final pulled = peel != null || follows && held;
        return !pulled && (fades || rawReduceMotionOf(context))
            ? FadeTransition(opacity: animation, child: page)
            : _Slide(
                animation: animation,
                over: secondaryAnimation,
                peel: peel,
                follows: follows && held,
                aside: follows || !held,
                child: page,
              );
      },
    );
  }
}

/// How far a finger has a page: from 0 to 1, and from which side.
class _Peel {
  const _Peel(this.far, this.side);

  final double far;

  // 1 from the left of the window, -1 from its right.
  final double side;
}

/// A page of a [OneApp] in a router's list of pages, which comes and goes as a
/// [OnePageRoute] does.
///
/// ```dart
/// Navigator(
///   pages: [
///     const OnePage<void>(child: Tasks()),
///     if (open != null) OnePage<void>(child: TaskPage(open!)),
///   ],
///   onDidRemovePage: (page) => close(),
/// )
/// ```
///
/// {@category App}
class OnePage<T> extends Page<T> {
  /// A page that shows [child].
  const OnePage({
    required this.child,
    this.maintainState = true,
    this.fullscreenDialog = false,
    this.allowSnapshotting = true,
    super.key,
    super.canPop,
    super.onPopInvoked,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// What it shows.
  final Widget child;

  /// As [ModalRoute.maintainState].
  final bool maintainState;

  /// As [PageRoute.fullscreenDialog].
  final bool fullscreenDialog;

  /// As [TransitionRoute.allowSnapshotting].
  final bool allowSnapshotting;

  @override
  Route<T> createRoute(BuildContext context) => _PagedRoute<T>(this);
}

// The route of a [OnePage]: what the router says of the page counts.
class _PagedRoute<T> extends OnePageRoute<T> {
  _PagedRoute(OnePage<T> page)
    : super(
        settings: page,
        allowSnapshotting: page.allowSnapshotting,
        builder: (context) => page.child,
      );

  OnePage<T> get _page => settings as OnePage<T>;

  @override
  WidgetBuilder get builder =>
      (context) => _page.child;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;
}

// The page's own way in and out, and its way aside for the one that comes over
// it. Under a finger it gets smaller where it is.
class _Slide extends StatefulWidget {
  const _Slide({
    required this.animation,
    required this.over,
    required this.peel,
    required this.follows,
    required this.aside,
    required this.child,
  });

  final Animation<double> animation, over;
  final _Peel? peel;

  // Whether a finger has a page of this navigator, on an iPhone: both pages are
  // where the finger has them.
  final bool follows;

  // Whether it goes aside for the page over it: not for one a finger has.
  final bool aside;
  final Widget child;

  @override
  State<_Slide> createState() => _SlideState();
}

class _SlideState extends State<_Slide> {
  late CurvedAnimation _in, _aside, _dim;

  @override
  void initState() {
    super.initState();
    _curve();
  }

  void _curve() {
    _in = CurvedAnimation(
      parent: widget.animation,
      curve: OneMotion.curve,
      reverseCurve: OneMotion.pageBackCurve.flipped,
    );
    _aside = CurvedAnimation(
      parent: widget.over,
      curve: OneMotion.curve,
      reverseCurve: OneMotion.pageBackCurve.flipped,
    );
    // It gets darker evenly, and is light again before the page over it is
    // gone.
    _dim = CurvedAnimation(
      parent: widget.over,
      curve: const Interval(0, 0.45),
      reverseCurve: const Interval(0.3, 1),
    );
  }

  void _letGo() {
    _in.dispose();
    _aside.dispose();
    _dim.dispose();
  }

  @override
  void didUpdateWidget(_Slide old) {
    super.didUpdateWidget(old);
    if (old.animation == widget.animation && old.over == widget.over) return;
    _letGo();
    _curve();
  }

  @override
  void dispose() {
    _letGo();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final way = Directionality.of(context) == TextDirection.ltr ? 1.0 : -1.0;
    return AnimatedBuilder(
      animation: Listenable.merge([widget.animation, widget.over]),
      builder: (context, page) {
        final peel = widget.peel;
        final follows = widget.follows;
        final gone = 1 - (follows ? widget.animation : _in).value;
        final far = peel?.far ?? 0;
        final side = peel == null ? way : peel.side;
        final aside = widget.aside
            ? (follows ? widget.over : _aside).value
            : 0.0;
        // Let go, it goes the rest of the way from where the finger had it.
        final x =
            side * (0.09 * far + (1 - 0.09 * far) * gone) - way * 0.3 * aside;
        final corner = BorderRadius.circular(34 * far.clamp(0.0, 1.0));
        return FractionalTranslation(
          translation: Offset(x, 0),
          child: Transform.scale(
            scale: 1 - 0.1 * far,
            child: ClipRRect(
              borderRadius: corner,
              clipBehavior: far > 0 ? Clip.antiAlias : Clip.none,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  color: Color.fromRGBO(
                    0,
                    0,
                    0,
                    widget.aside
                        ? 0.13 * (follows ? widget.over : _dim).value
                        : 0,
                  ),
                ),
                child: page,
              ),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

// Takes the page back with a finger from the screen's edge, or with Android's
// back gesture.
class _BackSwipe<T> extends StatefulWidget {
  const _BackSwipe({required this.route, required this.builder});

  final PageRoute<T> route;
  final Widget Function(BuildContext context, _Peel? peel, bool follows)
  builder;

  @override
  State<_BackSwipe<T>> createState() => _BackSwipeState<T>();
}

class _BackSwipeState<T> extends State<_BackSwipe<T>>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  // How far from an edge a finger may begin, how far it goes until the page is
  // as small as it gets, and how fast a throw is.
  static const double _edge = 24, _way = 170, _fast = 700;

  late final HorizontalDragGestureRecognizer _drag =
      HorizontalDragGestureRecognizer(
          debugOwner: this,
          supportedDevices: {PointerDeviceKind.touch},
        )
        ..onStart = ((_) => _begin(_side))
        ..onUpdate = _follow
        ..onEnd = _let
        ..onCancel = (() => _settle(back: false));
  late final AnimationController _far = AnimationController(vsync: this)
    ..addListener(_moved);
  NavigatorState? _navigator;
  double _side = 1;
  double _pulled = 0;
  bool _held = false;

  // Whether the page goes with the finger, as an iPhone's do, and doesn't get
  // smaller.
  bool _follows = false;

  PageRoute<T> get _route => widget.route;

  bool get _may =>
      _navigator == null &&
      _route.isCurrent &&
      !_route.isFirst &&
      !_route.fullscreenDialog &&
      _route.popGestureEnabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_navigator == null) {
      _follows = RawPlatformScope.of(context) == TargetPlatform.iOS;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _drag.dispose();
    _far.dispose();
    final navigator = _navigator;
    if (navigator != null && (_held || _follows)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted) navigator.didStopUserGesture();
      });
    }
    super.dispose();
  }

  void _begin(double side) {
    if (!_may) return;
    _navigator = _route.navigator;
    _held = true;
    _side = side;
    _pulled = 0;
    // A hair short of whole: the page under it is there to be seen.
    _route.handleStartBackGesture(progress: 0.9999);
  }

  void _moved() {
    if (_follows && _navigator != null) {
      _route.handleUpdateBackGestureProgress(
        progress: math.min(0.9999, 1 - _far.value),
      );
    }
    setState(() {});
  }

  void _follow(DragUpdateDetails details) {
    if (!_held) return;
    _pulled += (details.primaryDelta ?? 0) * _side;
    final way = _follows ? context.size!.width : _way;
    _far.value = (_pulled / way).clamp(0.0, 1.0);
  }

  void _let(DragEndDetails details) {
    final speed = details.velocity.pixelsPerSecond.dx * _side;
    _settle(back: speed.abs() >= _fast ? speed > 0 : _far.value > 0.4);
  }

  // Goes out from where it is, or back to its whole size, then tells the
  // route.
  void _settle({required bool back}) {
    if (!_held) return;
    _held = false;
    if (back && !_follows) {
      _route.handleCommitBackGesture();
      return;
    }
    _far
        .animateTo(
          back ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          curve: OneMotion.curve,
        )
        .whenCompleteOrCancel(() {
          if (!mounted || _navigator == null) return;
          _navigator = null;
          back
              ? _route.handleCommitBackGesture()
              : _route.handleCancelBackGesture();
        });
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    if (backEvent.isButtonEvent || !_may) return false;
    _begin(backEvent.swipeEdge == SwipeEdge.right ? -1 : 1);
    return _held;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) {
    if (_held) _far.value = backEvent.progress.clamp(0.0, 1.0);
  }

  @override
  void handleCommitBackGesture() => _settle(back: true);

  @override
  void handleCancelBackGesture() => _settle(back: false);

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget edge(double side, double inset) => Positioned(
      left: side > 0 ? 0 : null,
      right: side > 0 ? null : 0,
      top: 0,
      bottom: 0,
      width: inset > _edge ? inset : _edge,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (event) {
          if (!_may) return;
          _side = side;
          _drag.addPointer(event);
        },
      ),
    );
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.builder(
          context,
          _navigator == null || _follows ? null : _Peel(_far.value, _side),
          _follows,
        ),
        // On an iPhone only from where the page came in.
        if (!_route.isFirst) ...[
          if (!_follows || !rtl) edge(1, padding.left),
          if (!_follows || rtl) edge(-1, padding.right),
        ],
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('held', value: _held, ifTrue: 'held'));
  }
}
