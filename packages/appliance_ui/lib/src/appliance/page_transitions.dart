/// Appliance's page transition: the new page slides in a short way from the
/// end, and the one below moves back a little and gets darker. With it are
/// [AppliancePageRoute] and [AppliancePage].
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';

/// Appliance's page transition as a [PageTransitionsBuilder], for a
/// `PageTransitionsTheme`. For all platforms, use [appliancePageTransitions].
///
/// ```dart
/// ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: appliancePageTransitions))
/// ```
class AppliancePageTransitionsBuilder extends PageTransitionsBuilder {
  /// Appliance's page transition.
  const AppliancePageTransitionsBuilder();

  /// How far a new page slides in.
  static const double travel = 48;

  /// How far the page below moves back.
  static const double recede = 16;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 340);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 280);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _PageSlide(
    animation: animation,
    secondaryAnimation: secondaryAnimation,
    rises: route.fullscreenDialog,
    child: child,
  );
}

/// Appliance's page transition for each platform, on iOS with the swipe back
/// from the edge. [AppliancePageRoute] has it already; for `MaterialPageRoute`,
/// put it in the app's `ThemeData`.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: appliancePageTransitions)), home: const Home())
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> appliancePageTransitions = {
  TargetPlatform.android: AppliancePageTransitionsBuilder(),
  TargetPlatform.fuchsia: AppliancePageTransitionsBuilder(),
  // iOS's swipe back from the screen's edge, round Appliance's slide.
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    AppliancePageTransitionsBuilder(),
  ),
  TargetPlatform.linux: AppliancePageTransitionsBuilder(),
  TargetPlatform.macOS: AppliancePageTransitionsBuilder(),
  TargetPlatform.windows: AppliancePageTransitionsBuilder(),
};

/// The curve of a spring that doesn't bounce.
class _SpringCurve extends Curve {
  const _SpringCurve(this.omega);

  /// The frequency of the spring times the duration of the transition.
  final double omega;

  double _x(double t) => 1 - (1 + omega * t) * math.exp(-omega * t);

  @override
  double transformInternal(double t) => _x(t) / _x(1);
}

class _PageSlide extends StatefulWidget {
  const _PageSlide({
    required this.animation,
    required this.secondaryAnimation,
    required this.rises,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final bool rises;
  final Widget child;

  @override
  State<_PageSlide> createState() => _PageSlideState();
}

class _PageSlideState extends State<_PageSlide> {
  // √600 rad/s over 0.34 s: a lid's spring, settled by the end.
  static const _curve = _SpringCurve(8.3);

  late CurvedAnimation _in = _curved(widget.animation);
  late CurvedAnimation _under = _curved(widget.secondaryAnimation);

  CurvedAnimation _curved(Animation<double> parent) => CurvedAnimation(
    parent: parent,
    curve: _curve,
    reverseCurve: _curve.flipped,
  );

  @override
  void didUpdateWidget(_PageSlide old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _in.dispose();
      _in = _curved(widget.animation);
    }
    if (old.secondaryAnimation != widget.secondaryAnimation) {
      _under.dispose();
      _under = _curved(widget.secondaryAnimation);
    }
  }

  @override
  void dispose() {
    _in.dispose();
    _under.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    final end = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return AnimatedBuilder(
      animation: Listenable.merge([_in, _under]),
      child: widget.child,
      builder: (context, child) {
        final arrive = _in.value;
        final under = _under.value;
        // Solid within the first part of its run, so the page beneath never
        // shows through the words.
        final opacity = still ? arrive : (arrive / 0.35).clamp(0.0, 1.0);
        if (still) return Opacity(opacity: opacity, child: child);
        const travel = AppliancePageTransitionsBuilder.travel;
        final left = travel * (1 - arrive);
        final back = AppliancePageTransitionsBuilder.recede * under;
        final offset = widget.rises
            ? Offset(0, left)
            : Offset(end * (left - back), 0);
        Widget page = Transform.translate(offset: offset, child: child);
        if (under > 0) {
          // The page beneath dims as the new faceplate covers it.
          page = Stack(
            fit: StackFit.passthrough,
            children: [
              page,
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Color.fromRGBO(30, 24, 18, 0.10 * under),
                  ),
                ),
              ),
            ],
          );
        }
        return Opacity(opacity: opacity, child: page);
      },
    );
  }
}

/// A page of a [Router] or a [Navigator], with Appliance's background and page
/// transition.
///
/// ```dart
/// Navigator(pages: const [AppliancePage<void>(key: ValueKey('order'), child: OrderPage())], onDidRemovePage: (page) {})
/// ```
class AppliancePage<T> extends Page<T> {
  /// A page with [child].
  const AppliancePage({required this.child, super.key, super.name});

  /// The page.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) {
    Widget current(BuildContext context) {
      // The page as it stands now: a router that updates it in place hands
      // the route the new one.
      final page = ModalRoute.of(context)?.settings;
      return page is AppliancePage ? page.child : child;
    }

    return AppliancePageRoute<T>(settings: this, builder: current);
  }
}

/// A route with Appliance's background and page transition, as
/// `MaterialPageRoute` is in Material. On iOS a swipe from the edge goes back.
/// `ApplianceApp` uses it for its home and its named routes.
///
/// ```dart
/// Navigator.of(context).push(AppliancePageRoute<void>(builder: (context) => const ApplianceScreen(topBar: ApplianceAppBar(title: Text('Kettle')), body: Text('In stock'))))
/// ```
class AppliancePageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A route to the page of [builder].
  AppliancePageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  static const _builder = AppliancePageTransitionsBuilder();

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get motionDuration => _builder.transitionDuration;

  @override
  Duration get reverseMotionDuration => _builder.reverseTransitionDuration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    // A route scope for screen readers, as Material's page routes give.
    scopesRoute: true,
    explicitChildNodes: true,
    child: ApplianceHousing(child: builder(context)),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => (appliancePageTransitions[RawPlatformScope.of(context)] ?? _builder)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
