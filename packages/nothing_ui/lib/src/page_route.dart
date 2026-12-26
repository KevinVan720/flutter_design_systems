import 'package:flutter/services.dart' show PredictiveBackEvent, SwipeEdge;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/common.dart';
import 'surface/sight.dart';
import 'theme/theme.dart';

/// A page of a [NothingApp]: it fades in as it slides a little way from the
/// end of the line.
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
  }) : super(
         builder: (context) => NothingSight(child: builder(context)),
         transitionsBuilder: const NothingPageTransitionsBuilder(),
       );
}

/// The transition of a [NothingPageRoute], for a page a router makes
/// ([RawPage.transitionsBuilder]).
///
/// {@category App}
class NothingPageTransitionsBuilder extends PageTransitionsBuilder {
  /// The look's transition.
  const NothingPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 360);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _BackGesture<T>(
    route: route,
    builder: (context, held) => _Travel(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      held: held,
      child: child,
    ),
  );
}

// How far a page slides as it fades in.
const double _way = 64;

class _Travel extends StatelessWidget {
  const _Travel({
    required this.animation,
    required this.secondaryAnimation,
    required this.held,
    required this.child,
  });

  final Animation<double> animation, secondaryAnimation;

  // The side a finger pulls the page back from; null while none does.
  final SwipeEdge? held;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = ColoredBox(
      color: NothingTheme.of(context).colors.page,
      child: child,
    );
    final ahead = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: page,
      builder: (context, child) {
        final under = nothingEase.transform(secondaryAnimation.value);
        final edge = held;
        if (edge != null) {
          // By hand it moves as far as the finger asks, a card of its own.
          final gone = 1 - animation.value;
          final width = MediaQuery.sizeOf(context).width;
          return Transform.translate(
            offset: Offset(
              gone * width * 0.5 * (edge == SwipeEdge.left ? 1 : -1),
              0,
            ),
            child: Transform.scale(
              scale: 1 - 0.08 * gone,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  24 * (gone * 8).clamp(0, 1),
                ),
                child: child,
              ),
            ),
          );
        }
        final leaving = animation.status == AnimationStatus.reverse;
        final here = leaving
            ? Curves.easeInCubic.transform(animation.value)
            : nothingEase.transform(animation.value);
        return Opacity(
          opacity: leaving
              ? animation.value
              : (animation.value * 1.6).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(ahead * _way * ((1 - here) - under), 0),
            child: child,
          ),
        );
      },
    );
  }
}

// Hands Android's back gesture to the route while its page is the one shown.
class _BackGesture<T> extends StatefulWidget {
  const _BackGesture({required this.route, required this.builder});

  final PageRoute<T> route;
  final Widget Function(BuildContext context, SwipeEdge? held) builder;

  @override
  State<_BackGesture<T>> createState() => _BackGestureState<T>();
}

class _BackGestureState<T> extends State<_BackGesture<T>>
    with WidgetsBindingObserver {
  SwipeEdge? _held;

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
    setState(() => _held = backEvent.swipeEdge);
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
  Widget build(BuildContext context) => widget.builder(context, _held);
}
