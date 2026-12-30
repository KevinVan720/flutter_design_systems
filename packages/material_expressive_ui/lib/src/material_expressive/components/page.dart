/// Pages with the transitions and the back gestures of the platform.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PredictiveBackEvent, SwipeEdge;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawPageRouteTimes,
        RawPlatformScope,
        SwipeBackPageTransitionsBuilder,
        rawReduceMotionOf;

import '../internal/flutter/cupertino_page_transition.dart'
    show CupertinoPageTransition, CupertinoSlidePageTransitionsBuilder;
import '../parts/gesture_focus.dart';
import '../motion.dart';
import '../theme.dart';
import 'overlays.dart' show ExpressiveBackHandleRoute;
import 'page_transitions.dart';

/// A page for a router, with the transition and the back gesture of the
/// platform. Return it from a go_router route's `pageBuilder` with
/// `state.pageKey`.
class ExpressivePage<T> extends Page<T> {
  /// A page with [child].
  const ExpressivePage({
    required this.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The page.
  final Widget child;

  /// How long a page takes to open or close, except on iOS.
  static const Duration fadeForwardsDuration = Duration(milliseconds: 450);

  /// How long a page takes to open or close on iOS.
  static const Duration cupertinoDuration =
      CupertinoSlidePageTransitionsBuilder.duration;

  /// How a page follows a back gesture.
  static const Curve predictiveBackEasing = Cubic(0.1, 0.1, 0, 1);

  @override
  Route<T> createRoute(BuildContext context) => _ExpressivePageRoute<T>(
    page: this,
    platform: RawPlatformScope.of(context),
  );
}

/// Whether pages slide in from the side, as on iOS.
bool _slides(TargetPlatform platform) => platform == TargetPlatform.iOS;

/// The page transition of every platform but iOS and Android, for a
/// `PageTransitionsTheme`.
///
/// An `ExpressiveApp` has it already. For all platforms use
/// [expressivePageTransitions].
class ExpressivePageTransitionsBuilder extends PageTransitionsBuilder {
  /// The page transition.
  const ExpressivePageTransitionsBuilder();

  @override
  Duration get transitionDuration => ExpressivePage.fadeForwardsDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _delegatedPageTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _FadeForwardsBeneath(
    animation: secondaryAnimation,
    child: _FadeForwardsIn(animation: animation, child: child),
  );
}

/// A route with the transition and the back gesture of the platform, for
/// `Navigator.push`, as `MaterialPageRoute` is for Material.
///
/// ```dart
/// Navigator.of(context).push(ExpressivePageRoute<void>(builder: (context) => const BookPage()))
/// ```
class ExpressivePageRoute<T> extends PageRoute<T>
    with
        RawPageRouteTimes<T>,
        ExpressivePredictiveBackRoute<T>,
        ExpressiveBackHandleRoute<T> {
  /// A route for the page [builder] builds.
  ExpressivePageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  /// The platform for which it was opened.
  TargetPlatform? _platform;

  TargetPlatform get _at => _platform ?? defaultTargetPlatform;

  /// The page.
  Widget _child(BuildContext context) => builder(context);

  @override
  void install() {
    _platform ??= RawPlatformScope.of(navigator!.context);
    super.install();
  }

  @override
  TargetPlatform get predictiveBackPlatform => _at;

  @override
  Duration get motionDuration => _slides(_at)
      ? ExpressivePage.cupertinoDuration
      : ExpressivePage.fadeForwardsDuration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _delegatedPageTransition;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: ColoredBox(
      color: context.expressiveTheme.colors.surface,
      child: SizedBox.expand(child: _child(context)),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final platform = _platform = RawPlatformScope.of(context);
    if (_slides(platform)) {
      // The Cupertino slide, with ui_core's edge swipe round it; under Reduce
      // Motion the page fades in its place.
      return SwipeBackPageTransitionsBuilder(
        rawReduceMotionOf(context)
            ? const _FadeInPlace()
            : const CupertinoSlidePageTransitionsBuilder(),
      ).buildTransitions<T>(
        this,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    return _FadeForwardsBeneath(
      animation: secondaryAnimation,
      child: ExpressivePredictiveBackTransition(
        route: this,
        animation: animation,
        child: child,
      ),
    );
  }
}

/// The route of an [ExpressivePage].
class _ExpressivePageRoute<T> extends ExpressivePageRoute<T> {
  _ExpressivePageRoute({
    required ExpressivePage<T> page,
    required TargetPlatform platform,
  }) : super(settings: page, builder: _unused) {
    _platform = platform;
  }

  static Widget _unused(BuildContext context) => const SizedBox.shrink();

  @override
  Widget _child(BuildContext context) => (settings as ExpressivePage<T>).child;
}

// A page under Reduce Motion: a fade, in the time of the route.
class _FadeInPlace extends PageTransitionsBuilder {
  const _FadeInPlace();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}

/// A route that follows the back gesture of Android.
mixin ExpressivePredictiveBackRoute<T> on PageRoute<T> {
  late final _BackGestureObserver _observer = _BackGestureObserver(this);
  final ExpressiveGestureFocus _gestureFocus = ExpressiveGestureFocus();

  /// The start of the back gesture, or null.
  PredictiveBackEvent? _startEvent;
  PredictiveBackEvent? _currentEvent;

  /// How far the gesture had gone when it was done; null before.
  double? _committedAt;

  /// The platform whose back gesture it follows.
  TargetPlatform get predictiveBackPlatform =>
      RawPlatformScope.of(navigator!.context);

  @override
  void install() {
    super.install();
    WidgetsBinding.instance.addObserver(_observer);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_observer);
    super.dispose();
  }

  /// Takes the back gesture when this is the page on the screen.
  bool _claim(PredictiveBackEvent event) {
    final navigator = this.navigator;
    if (navigator == null ||
        event.isButtonEvent ||
        !isCurrent ||
        !popGestureEnabled ||
        _slides(predictiveBackPlatform) ||
        !_onStage(navigator)) {
      return false;
    }
    _startEvent = _currentEvent = event;
    _committedAt = null;
    // The gesture takes the focus out of the route; cancelled, the route
    // has it back.
    _gestureFocus.hold(this);
    handleStartBackGesture(progress: 1 - event.progress);
    return true;
  }

  void _follow(PredictiveBackEvent event) {
    _currentEvent = event;
    handleUpdateBackGestureProgress(progress: 1 - event.progress);
  }

  @override
  void handleCancelBackGesture() => _settle(pop: false);

  @override
  void handleCommitBackGesture() => _settle(pop: true);

  /// Ends the gesture: closes the page, or brings it back.
  void _settle({required bool pop}) {
    final navigator = this.navigator;
    final controller = this.controller;
    if (navigator == null || controller == null) return;
    final spring = ExpressiveMotion.of(navigator.context).defaultSpatial;
    void done() {
      _startEvent = _currentEvent = null;
      navigator.didStopUserGesture();
    }

    if (pop) {
      _committedAt = _currentEvent?.progress ?? 1 - controller.value;
      if (isCurrent) navigator.pop();
      // A gesture released at its full progress has already arrived: the
      // pop finished inline.
      if (!controller.isAnimating) return done();
      controller
          .animateBackWith(
            rawSpringSimulation(spring, from: controller.value, to: 0),
          )
          .whenCompleteOrCancel(done);
    } else {
      if (controller.isCompleted) return done();
      controller
          .animateWith(
            rawSpringSimulation(spring, from: controller.value, to: 1),
          )
          .whenCompleteOrCancel(done);
    }
  }
}

/// Whether the pages of [navigator] are on the screen.
bool _onStage(NavigatorState navigator) {
  var shown = true;
  navigator.context.visitAncestorElements((element) {
    final widget = element.widget;
    if ((widget is Offstage && widget.offstage) ||
        (widget is TickerMode && !widget.enabled)) {
      shown = false;
    }
    return shown;
  });
  if (!shown) return false;
  for (
    ModalRoute<Object?>? enclosing = ModalRoute.of(navigator.context);
    enclosing != null;
    enclosing = enclosing.navigator == null
        ? null
        : ModalRoute.of(enclosing.navigator!.context)
  ) {
    if (!enclosing.isCurrent) return false;
  }
  return true;
}

/// Gives the back gesture of Android to a route.
class _BackGestureObserver with WidgetsBindingObserver {
  _BackGestureObserver(this.route);

  final ExpressivePredictiveBackRoute<dynamic> route;

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) =>
      route._claim(backEvent);

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) =>
      route._follow(backEvent);

  @override
  void handleCancelBackGesture() => route.handleCancelBackGesture();

  @override
  void handleCommitBackGesture() => route.handleCommitBackGesture();
}

/// How a page moves while another opens over it.
Widget? _delegatedPageTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  bool allowSnapshotting,
  Widget? child,
) => rawReduceMotionOf(context)
    ? child
    : _slides(RawPlatformScope.of(context))
    ? CupertinoPageTransition.delegatedTransition(
        context,
        animation,
        secondaryAnimation,
        allowSnapshotting,
        child,
      )
    : _FadeForwardsBeneath(
        animation: secondaryAnimation,
        child: child ?? const SizedBox.shrink(),
      );

// AOSP's activity transition (android-37.2, data/res/anim/
// activity_{open,close}_{enter,exit}.xml): the platform-owned push
//.

/// How far a page moves.
const _kTravel = 96.0;

/// How long the transition takes.
const _kClock = 450.0;

/// How long the page fades.
const _kFade = 83.0;

/// When a page that opens starts to fade.
const _kOpenFadeStart = 50.0;

/// When a page that closes starts to fade.
const _kCloseFadeStart = 35.0;

/// The curve of the movement.
const Curve _kTravelCurve = Curves.easeInOutCubicEmphasized;

/// The curve of the fade when a page opens.
const Curve _kFadeIn = Interval(
  _kOpenFadeStart / _kClock,
  (_kOpenFadeStart + _kFade) / _kClock,
);

/// The curve of the fade when a page closes.
const Curve _kFadeOut = Interval(
  1 - (_kCloseFadeStart + _kFade) / _kClock,
  1 - _kCloseFadeStart / _kClock,
);

// The predictive back motion spec (Android design guidance, "Predictive
// back › Motion specs"; the same constants as Flutter's
// PredictiveBackPageTransitionsBuilder).

/// How small the page gets during a back gesture.
const _kBackMinScale = 0.9;

/// How far the page moves during a back gesture.
const _kBackDivision = 20.0;
const _kBackMargin = 8.0;

/// The corners of the page when those of the screen aren't known.
const _kBackDeviceCorner = 32.0;

/// The size and the place of the page during a back gesture.
@visibleForTesting
({double scale, Offset offset, double corner})
expressivePredictiveBackGeometry({
  required Size size,
  required double progress,
  SwipeEdge edge = SwipeEdge.left,
  double startY = 0,
  double touchY = 0,
}) {
  final eased = ExpressivePage.predictiveBackEasing.transform(
    progress.clamp(0.0, 1.0),
  );
  final xMax = size.width / _kBackDivision - _kBackMargin;
  final yMax = size.height / _kBackDivision - _kBackMargin;
  final rawY = touchY - startY;
  // Flutter's vertical follow, eyeballed on a Pixel 9 running Android 16.
  final y = size.height <= 0
      ? 0.0
      : (Curves.easeOut.transform((rawY.abs() / size.height).clamp(0.0, 1.0)) *
                rawY.sign *
                yMax)
            .clamp(-yMax, yMax);
  return (
    scale: lerpDouble(1, _kBackMinScale, eased)!,
    offset: Offset(xMax * eased * (edge == SwipeEdge.left ? 1 : -1), y),
    corner: _kBackDeviceCorner * eased,
  );
}

/// The transition of a page that follows the back gesture of Android.
class ExpressivePredictiveBackTransition extends StatefulWidget {
  /// The transition of [child].
  const ExpressivePredictiveBackTransition({
    required this.route,
    required this.animation,
    required this.child,
    this.rise = false,
    super.key,
  });

  /// The route.
  final ExpressivePredictiveBackRoute<dynamic> route;

  /// The animation of the route.
  final Animation<double> animation;

  /// Whether the page comes from the bottom.
  final bool rise;

  /// The page.
  final Widget child;

  @override
  State<ExpressivePredictiveBackTransition> createState() =>
      _PredictiveBackTransitionState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressivePredictiveBackRoute<dynamic>>(
          'route',
          route,
        ),
      )
      ..add(DiagnosticsProperty<Animation<double>>('animation', animation))
      ..add(FlagProperty('rise', value: rise, ifTrue: 'rise'));
  }
}

class _PredictiveBackTransitionState
    extends State<ExpressivePredictiveBackTransition> {
  late CurvedAnimation _travel;
  late CurvedAnimation _fade;

  @override
  void initState() {
    super.initState();
    _curve();
  }

  @override
  void didUpdateWidget(ExpressivePredictiveBackTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      _travel.dispose();
      _fade.dispose();
      _curve();
    }
  }

  void _curve() {
    _travel = CurvedAnimation(
      parent: widget.animation,
      curve: _kTravelCurve,
      reverseCurve: _kTravelCurve.flipped,
    );
    _fade = CurvedAnimation(
      parent: widget.animation,
      curve: _kFadeIn,
      reverseCurve: _kFadeOut,
    );
  }

  @override
  void dispose() {
    _travel.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.animation,
    builder: (context, child) {
      final route = widget.route;
      final value = widget.animation.value;
      final sign = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
      final rise = widget.rise;
      // Under Reduce Motion the page fades in its place. One that rises has
      // no springs then, and follows a finger as ever.
      final still = !rise && rawReduceMotionOf(context);
      var offset = rise || still
          ? Offset.zero
          : Offset(_kTravel * (1 - _travel.value) * sign, 0);
      var lift = rise ? Offset(0, 1 - value) : Offset.zero;
      var scale = 1.0;
      var opacity = rise
          ? 1.0
          : still
          ? value
          : _fade.value;
      BorderRadius? corners;
      final gesture = route.popGestureInProgress && route._startEvent != null;
      if (gesture) {
        // The predictive back frame at the gesture's progress (the route's
        // value read backwards); after a commit, the frame the gesture
        // left, fading out as the spring carries the pop.
        final committed = route._committedAt;
        final geometry = expressivePredictiveBackGeometry(
          size: MediaQuery.sizeOf(context),
          progress: committed ?? 1 - value,
          edge: route._currentEvent?.swipeEdge ?? SwipeEdge.left,
          startY: route._startEvent?.touchOffset?.dy ?? 0,
          touchY: route._currentEvent?.touchOffset?.dy ?? 0,
        );
        offset = geometry.offset;
        lift = Offset.zero;
        scale = geometry.scale;
        opacity = committed == null || committed >= 1
            ? 1
            : (value / (1 - committed)).clamp(0.0, 1.0);
        corners =
            MediaQuery.maybeDisplayCornerRadiiOf(context) ??
            BorderRadius.all(Radius.circular(geometry.corner));
      }
      return IgnorePointer(
        // A page on its way out, or under the finger, takes no taps.
        ignoring: gesture || widget.animation.status == AnimationStatus.reverse,
        child: Transform.translate(
          offset: offset,
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity,
              child: ClipRRect(
                borderRadius: corners ?? BorderRadius.zero,
                clipBehavior: corners == null ? Clip.none : Clip.antiAlias,
                child: FractionalTranslation(translation: lift, child: child),
              ),
            ),
          ),
        ),
      );
    },
    child: widget.child,
  );
}

/// The transition of a page with another route.
class _FadeForwardsIn extends StatefulWidget {
  const _FadeForwardsIn({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_FadeForwardsIn> createState() => _FadeForwardsInState();
}

class _FadeForwardsInState extends State<_FadeForwardsIn> {
  late CurvedAnimation _travel;
  late CurvedAnimation _fade;

  @override
  void initState() {
    super.initState();
    _curve();
  }

  void _curve() {
    _travel = CurvedAnimation(
      parent: widget.animation,
      curve: _kTravelCurve,
      reverseCurve: _kTravelCurve.flipped,
    );
    _fade = CurvedAnimation(
      parent: widget.animation,
      curve: _kFadeIn,
      reverseCurve: _kFadeOut,
    );
  }

  @override
  void didUpdateWidget(_FadeForwardsIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      _travel.dispose();
      _fade.dispose();
      _curve();
    }
  }

  @override
  void dispose() {
    _travel.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.animation,
    builder: (context, child) {
      final sign = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
      final still = rawReduceMotionOf(context);
      return IgnorePointer(
        // A page on its way out takes no taps.
        ignoring: widget.animation.status == AnimationStatus.reverse,
        child: Transform.translate(
          offset: still
              ? Offset.zero
              : Offset(_kTravel * (1 - _travel.value) * sign, 0),
          child: Opacity(
            opacity: still ? widget.animation.value : _fade.value,
            child: child,
          ),
        ),
      );
    },
    child: widget.child,
  );
}

/// The transition of the page below one that opens or closes.
class _FadeForwardsBeneath extends StatefulWidget {
  const _FadeForwardsBeneath({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_FadeForwardsBeneath> createState() => _FadeForwardsBeneathState();
}

class _FadeForwardsBeneathState extends State<_FadeForwardsBeneath> {
  late CurvedAnimation _travel = _curve();

  CurvedAnimation _curve() => CurvedAnimation(
    parent: widget.animation,
    curve: _kTravelCurve,
    reverseCurve: _kTravelCurve.flipped,
  );

  @override
  void didUpdateWidget(_FadeForwardsBeneath oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      _travel.dispose();
      _travel = _curve();
    }
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _travel,
    builder: (context, child) {
      final sign = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
      return Transform.translate(
        offset: rawReduceMotionOf(context)
            ? Offset.zero
            : Offset(-_kTravel * _travel.value * sign, 0),
        child: child,
      );
    },
    child: widget.child,
  );
}
