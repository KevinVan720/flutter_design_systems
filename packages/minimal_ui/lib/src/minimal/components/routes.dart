import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../theme.dart';

/// Minimal's page transitions.

/// Minimal's page transition for every platform. A [MinimalApp] already has it;
/// in a `MaterialApp`, put it in the `ThemeData`:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     pageTransitionsTheme: const PageTransitionsTheme(
///       builders: minimalPageTransitions,
///     ),
///   ),
///   builder: (context, child) =>
///       MinimalTheme(data: MinimalThemeData.standard(), child: child!),
///   home: const InboxPage(),
/// )
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> minimalPageTransitions = {
  TargetPlatform.android: MinimalPageTransitions(),
  TargetPlatform.fuchsia: MinimalPageTransitions(),
  // iOS's swipe back from the screen's leading edge, round Minimal's push.
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(MinimalPageTransitions()),
  TargetPlatform.linux: MinimalPageTransitions(),
  TargetPlatform.macOS: MinimalPageTransitions(),
  TargetPlatform.windows: MinimalPageTransitions(),
};

/// Minimal's page transition. Usually take [minimalPageTransitions], which also
/// has the swipe back of iOS.
class MinimalPageTransitions extends PageTransitionsBuilder {
  /// Minimal's page transition.
  const MinimalPageTransitions();

  @override
  Duration get transitionDuration => MinimalChromeMetrics.push;

  @override
  Duration get reverseTransitionDuration => MinimalChromeMetrics.pop;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Under the platform's reduce-motion setting the page simply stands.
    if (context.minimalStill) return child;
    // A driven tween, not a CurvedAnimation: nothing to dispose, so a
    // rebuilt transition leaks nothing.
    final eased = animation.drive(
      CurveTween(curve: MinimalMotion.of(context).curve),
    );
    final width = MediaQuery.sizeOf(context).width;
    final shift = width == 0 ? 0.0 : MinimalChromeMetrics.pushSlide / width;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return FadeTransition(
      opacity: eased,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(rtl ? -shift : shift, 0),
          end: Offset.zero,
        ).animate(eased),
        child: child,
      ),
    );
  }
}

/// A route that fades in, for another view beside the current one, such as
/// another workspace. For a page opened from this one use a `MinimalPageRoute`,
/// which has the swipe back of iOS.
///
/// ```dart
/// Navigator.of(context).push(MinimalFadeRoute<void>(builder: (_) => const InboxPage()))
/// ```
class MinimalFadeRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A route to the page of [builder].
  MinimalFadeRoute({required this.builder, super.settings});

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  Duration get motionDuration => MinimalChromeMetrics.fadeIn;

  @override
  Duration get reverseMotionDuration => MinimalChromeMetrics.fadeOut;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get barrierDismissible => false;

  @override
  bool get maintainState => true;

  @override
  bool get opaque => true;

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
  ) => context.minimalStill
      ? child
      : FadeTransition(
          opacity: animation.drive(
            CurveTween(curve: MinimalMotion.of(context).curve),
          ),
          child: child,
        );
}
