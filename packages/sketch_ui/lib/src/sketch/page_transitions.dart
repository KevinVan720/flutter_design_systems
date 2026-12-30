/// Sketch's page transition.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Sketch's page transition: the new page covers the old one, and then its
/// content fades in and moves a little. With Reduce Motion it only fades.
///
/// Give it to a `PageTransitionsTheme`, or use [sketchPageTransitions] for all
/// platforms.
///
/// ```dart
/// ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: sketchPageTransitions))
/// ```
///
/// {@category Shell and navigation}
class SketchPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Sketch's page transition.
  const SketchPageTransitionsBuilder();

  /// How far the content of the new page moves.
  static const double travel = 24;

  /// How much of the transition is over when the content begins to show, from 0
  /// to 1.
  static const double paperShare = 0.35;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _PageSettle(
    animation: animation,
    rises: route.fullscreenDialog,
    child: child,
  );
}

/// Sketch's page transition for every platform, for a `PageTransitionsTheme`.
/// On iOS a swipe from the edge goes back.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: sketchPageTransitions)))
/// ```
///
/// {@category Shell and navigation}
const Map<TargetPlatform, PageTransitionsBuilder> sketchPageTransitions = {
  TargetPlatform.android: SketchPageTransitionsBuilder(),
  TargetPlatform.fuchsia: SketchPageTransitionsBuilder(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    SketchPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: SketchPageTransitionsBuilder(),
  TargetPlatform.macOS: SketchPageTransitionsBuilder(),
  TargetPlatform.windows: SketchPageTransitionsBuilder(),
};

// A critically damped spring's way from 0 to 1, as a curve over the
// route's fixed duration: no overshoot, settled by the end.
class _SpringCurve extends Curve {
  const _SpringCurve(this.omega);

  final double omega;

  double _x(double t) => 1 - (1 + omega * t) * math.exp(-omega * t);

  @override
  double transformInternal(double t) => _x(t) / _x(1);
}

class _PageSettle extends StatefulWidget {
  const _PageSettle({
    required this.animation,
    required this.rises,
    required this.child,
  });

  final Animation<double> animation;
  final bool rises;
  final Widget child;

  @override
  State<_PageSettle> createState() => _PageSettleState();
}

class _PageSettleState extends State<_PageSettle> {
  // ω 8 over 0.3 s: settled by the end, never past it.
  static const _curve = _SpringCurve(8);

  late CurvedAnimation _travel = _curved(widget.animation);

  CurvedAnimation _curved(Animation<double> parent) => CurvedAnimation(
    parent: parent,
    curve: _curve,
    reverseCurve: _curve.flipped,
  );

  @override
  void didUpdateWidget(_PageSettle old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _travel.dispose();
      _travel = _curved(widget.animation);
    }
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    final end = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    final theme = SketchTheme.of(context);
    final paper = theme.colors.paper;
    // Without SketchEffects.pageTravel the page fades through the paper alone.
    final travels = theme.effects.pageTravel;
    return AnimatedBuilder(
      animation: _travel,
      child: widget.child,
      builder: (context, child) {
        // Through plain paper, on the run's own clock: the sheet first,
        // then its words. One page's words never cross another's.
        final run = widget.animation.value.clamp(0.0, 1.0);
        const share = SketchPageTransitionsBuilder.paperShare;
        final sheet = (run / share).clamp(0.0, 1.0);
        final words = ((run - share) / (1 - share)).clamp(0.0, 1.0);
        final travel = still || !travels
            ? 0.0
            : SketchPageTransitionsBuilder.travel;
        final left = travel * (1 - _travel.value);
        final offset = widget.rises
            ? Offset(0, left * 1.5)
            : Offset(end * left, 0);
        return Opacity(
          opacity: sheet,
          child: ColoredBox(
            color: paper,
            child: Opacity(
              opacity: words,
              child: Transform.translate(offset: offset, child: child),
            ),
          ),
        );
      },
    );
  }
}

/// A page for a router that opens with Sketch's transition
/// ([SketchPageTransitionsBuilder]). On iOS a swipe from the edge goes back. In
/// go_router, return it from `pageBuilder` with `state.pageKey`.
///
/// ```dart
/// Navigator(pages: [SketchPage(child: home)], onDidRemovePage: (page) {})
/// ```
///
/// {@category Shell and navigation}
class SketchPage<T> extends Page<T> {
  /// A page with [child].
  const SketchPage({required this.child, super.key, super.name});

  /// The page's content.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _SketchPageRoute<T>(this);
}

/// A route that opens a page with Sketch's transition. On iOS a swipe from the
/// edge goes back. [SketchApp] uses it for its routes; for a router, use
/// [SketchPage].
///
/// ```dart
/// Navigator.of(context).push(SketchPageRoute<void>(builder: (context) => const SketchScreen(topBar: SketchAppBar(title: Text('Stoner')), body: SizedBox())))
/// ```
///
/// {@category Shell and navigation}
class SketchPageRoute<T> extends RawPageRoute<T> {
  /// A route to the page that [builder] builds.
  SketchPageRoute({
    required super.builder,
    super.maintainState,
    super.settings,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
    super.barrierDismissible,
  }) : super(transitionsBuilder: const SketchPageTransitionsBuilder());
}

class _SketchPageRoute<T> extends PageRoute<T> {
  _SketchPageRoute(SketchPage<T> page) : super(settings: page);

  static const _builder = SketchPageTransitionsBuilder();

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => _builder.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _builder.reverseTransitionDuration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: (settings as SketchPage<T>).child,
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => (sketchPageTransitions[RawPlatformScope.of(context)] ?? _builder)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
