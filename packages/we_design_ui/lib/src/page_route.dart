import 'package:flutter/services.dart' show PredictiveBackEvent, SwipeEdge;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/common.dart';
import 'surface/sight.dart';
import 'theme/colors.dart';
import 'theme/theme.dart';

/// A page of a [WeApp]: it slides in from the end of the line and fades in
/// meanwhile, over the page before.
///
/// On iOS a swipe from the edge takes it back, and it follows the finger. On
/// Android it follows the system's back gesture.
///
/// {@category App}
class WePageRoute<T> extends RawPageRoute<T> {
  /// A page built by [builder].
  WePageRoute({
    required WidgetBuilder builder,
    super.settings,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
  }) : super(
         builder: (context) =>
             WeSight(child: RawStatusBarScrollToTop(child: builder(context))),
         transitionsBuilder: const WePageTransitionsBuilder(),
       );
}

/// A page of a [WeApp] in a router's list of pages, which comes and goes
/// as a [WePageRoute] does.
///
/// ```dart
/// Navigator(
///   pages: [
///     const WePage<void>(child: Tasks()),
///     if (open != null) WePage<void>(child: TaskPage(open!)),
///   ],
///   onDidRemovePage: (page) => close(),
/// )
/// ```
///
/// {@category App}
class WePage<T> extends RawPage<T> {
  /// A page that shows [child].
  const WePage({
    required super.child,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.key,
    super.canPop,
    super.onPopInvoked,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(transitionsBuilder: const WePageTransitionsBuilder());

  @override
  Widget get child =>
      WeSight(child: RawStatusBarScrollToTop(child: super.child));
}

/// The transition of a [WePageRoute], for a page a router makes
/// ([RawPage.transitionsBuilder]).
///
/// {@category App}
class WePageTransitionsBuilder extends PageTransitionsBuilder {
  /// The look's transition.
  const WePageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: _time);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: _time);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _BackGesture<T>(
    route: route,
    builder: (context, held, letGo) => _Travel(
      route: route,
      animation: animation,
      held: held,
      letGo: letGo,
      child: child,
    ),
  );
}

// How long a page takes.
const int _time = 200;

class _Travel extends StatelessWidget {
  const _Travel({
    required this.route,
    required this.animation,
    required this.held,
    required this.letGo,
    required this.child,
  });

  final PageRoute<Object?> route;
  final Animation<double> animation;

  // The side a finger pulls the page back from on Android; null while none
  // does.
  final SwipeEdge? held;

  // How far in the page was when the finger let it go for good.
  final double? letGo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = WeTheme.of(context).colors;
    final ahead = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    return AnimatedBuilder(
      animation: animation,
      child: ColoredBox(color: colors.page, child: child),
      builder: (context, child) {
        final pulled = route.navigator?.userGestureInProgress ?? false;
        if (held case final edge?) {
          return _card(context, edge, colors, child!);
        }
        // Under a finger the page is whole and goes with it.
        final way = pulled
            ? animation.value
            : animation.status == AnimationStatus.reverse
            ? 1 - weEase.transform(1 - animation.value)
            : weEase.transform(animation.value);
        return Opacity(
          opacity: pulled ? 1 : way,
          child: FractionalTranslation(
            translation: Offset(ahead * (1 - way), 0),
            child: child,
          ),
        );
      },
    );
  }

  // The page as a card that a finger pulls back, over the darkened one before
  // it. Let go, it fades as it slides on.
  Widget _card(
    BuildContext context,
    SwipeEdge edge,
    WeColors colors,
    Widget page,
  ) {
    final way = edge == SwipeEdge.left ? 1 : -1;
    final start = letGo;
    final pull = const Cubic(
      0.1,
      0.1,
      0,
      1,
    ).transform(1 - (start ?? animation.value));
    final on = start == null || start == 0 ? 0.0 : 1 - animation.value / start;
    final room = MediaQuery.sizeOf(context).width * 0.05 - 8;
    return ColoredBox(
      color: const Color(0xFF000000).withValues(
        alpha: (colors.isDark ? 0.8 : 0.2) * (pull * 4).clamp(0, 1) * (1 - on),
      ),
      child: Opacity(
        opacity: (1 - on * 2.5).clamp(0, 1),
        child: Transform.translate(
          offset: Offset(way * (room * pull + 96 * on), 0),
          child: Transform.scale(
            scale: 1 - 0.1 * pull,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28 * (pull * 4).clamp(0, 1)),
              child: page,
            ),
          ),
        ),
      ),
    );
  }
}

// Hands Android's back gesture to the route while its page is the one shown.
class _BackGesture<T> extends StatefulWidget {
  const _BackGesture({required this.route, required this.builder});

  final PageRoute<T> route;
  final Widget Function(BuildContext context, SwipeEdge? held, double? letGo)
  builder;

  @override
  State<_BackGesture<T>> createState() => _BackGestureState<T>();
}

class _BackGestureState<T> extends State<_BackGesture<T>>
    with WidgetsBindingObserver {
  SwipeEdge? _held;
  double? _letGo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    final route = widget.route;
    if (backEvent.isButtonEvent ||
        !route.isCurrent ||
        !route.popGestureEnabled ||
        rawReduceMotionOf(context)) {
      return false;
    }
    route.handleStartBackGesture(progress: 1 - backEvent.progress);
    setState(() {
      _held = backEvent.swipeEdge;
      _letGo = null;
    });
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) => widget
      .route
      .handleUpdateBackGestureProgress(progress: 1 - backEvent.progress);

  @override
  void handleCancelBackGesture() {
    widget.route.handleCancelBackGesture();
    _let();
  }

  @override
  void handleCommitBackGesture() {
    setState(() => _letGo = widget.route.animation?.value);
    widget.route.handleCommitBackGesture();
    _let();
  }

  // The page keeps the way it was pulled until it has settled.
  void _let() {
    final way = widget.route.animation;
    if (way == null || !way.isAnimating) {
      if (mounted) setState(() => _held = null);
      return;
    }
    void settled(AnimationStatus status) {
      if (status.isAnimating) return;
      way.removeStatusListener(settled);
      if (mounted) setState(() => _held = null);
    }

    way.addStatusListener(settled);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _held, _letGo);
}
