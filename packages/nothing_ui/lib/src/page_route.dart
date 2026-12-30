import 'package:flutter/services.dart' show PredictiveBackEvent, SwipeEdge;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface/sight.dart';
import 'theme/colors.dart';
import 'theme/theme.dart';

/// A page of a [NothingApp]: it fades in at once as what is on it slides in from
/// the end of the line, and what is on the page before slides away with it.
///
/// On iOS a swipe from the edge takes it back, and it follows the finger. On
/// Android it follows the system's back gesture.
///
/// {@category App}
class NothingPageRoute<T> extends RawPageRoute<T> {
  /// A page built by [builder].
  NothingPageRoute({
    required WidgetBuilder builder,
    super.settings,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
  }) : super(
         builder: (context) => NothingSight(
           child: RawStatusBarScrollToTop(child: builder(context)),
         ),
         transitionsBuilder: const NothingPageTransitionsBuilder(),
       );
}

/// A page of a [NothingApp] in a router's list of pages, which comes and goes
/// as a [NothingPageRoute] does.
///
/// ```dart
/// Navigator(
///   pages: [
///     const NothingPage<void>(child: Tasks()),
///     if (open != null) NothingPage<void>(child: TaskPage(open!)),
///   ],
///   onDidRemovePage: (page) => close(),
/// )
/// ```
///
/// {@category App}
class NothingPage<T> extends RawPage<T> {
  /// A page that shows [child].
  const NothingPage({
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
  }) : super(transitionsBuilder: const NothingPageTransitionsBuilder());

  @override
  Widget get child =>
      NothingSight(child: RawStatusBarScrollToTop(child: super.child));
}

/// The transition of a [NothingPageRoute], for a page a router makes
/// ([RawPage.transitionsBuilder]).
///
/// {@category App}
class NothingPageTransitionsBuilder extends PageTransitionsBuilder {
  /// The look's transition.
  const NothingPageTransitionsBuilder();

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
      secondaryAnimation: secondaryAnimation,
      held: held,
      letGo: letGo,
      child: child,
    ),
  );
}

// How long a page takes, and how far what is on it slides.
const int _time = 450;
const double _way = 96;
const Curve _slide = Curves.easeInOutCubicEmphasized;

// How far a page has faded [after] so many milliseconds: in 83 of them.
double _fade(double way, int after) =>
    ((way * _time - after) / 83).clamp(0.0, 1.0);

class _Travel extends StatelessWidget {
  const _Travel({
    required this.route,
    required this.animation,
    required this.secondaryAnimation,
    required this.held,
    required this.letGo,
    required this.child,
  });

  final PageRoute<Object?> route;
  final Animation<double> animation, secondaryAnimation;

  // The side a finger pulls the page back from on Android; null while none
  // does.
  final SwipeEdge? held;

  // How far in the page was when the finger let it go for good.
  final double? letGo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = NothingTheme.of(context).colors;
    final ahead = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    // The ground stays where it is, so that no edge shows as things slide.
    Widget page(double dx, Widget? child) => ColoredBox(
      color: colors.page,
      child: Transform.translate(offset: Offset(dx, 0), child: child),
    );
    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: child,
      builder: (context, child) {
        final pulled = route.navigator?.userGestureInProgress ?? false;
        final over = secondaryAnimation.value;
        final under = pulled
            ? over
            : secondaryAnimation.status == AnimationStatus.reverse
            ? 1 - _slide.transform(1 - over)
            : _slide.transform(over);
        if (held case final edge?) {
          return _card(context, edge, colors, page(0, child));
        }
        if (pulled && !animation.isCompleted) {
          return FractionalTranslation(
            translation: Offset(ahead * (1 - animation.value), 0),
            child: page(0, child),
          );
        }
        final leaving = animation.status == AnimationStatus.reverse;
        final gone = 1 - animation.value;
        final off = leaving
            ? _slide.transform(gone)
            : 1 - _slide.transform(animation.value);
        return Opacity(
          opacity: leaving ? 1 - _fade(gone, 35) : _fade(animation.value, 50),
          child: page(ahead * _way * (off - under), child),
        );
      },
    );
  }

  // The page as a card that a finger pulls back, over the darkened one before
  // it. Let go, it fades as it slides on.
  Widget _card(
    BuildContext context,
    SwipeEdge edge,
    NothingColors colors,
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
          offset: Offset(way * (room * pull + _way * on), 0),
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
