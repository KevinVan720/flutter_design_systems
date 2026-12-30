import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import '../parts/layer.dart';
import 'page_motion.dart';

/// A page for a router such as go_router, with Fluent's transition on every
/// platform and the swipe back on iOS.
///
/// A [Fluent2Scaffold] inside it shows a back button by itself.
///
/// ```dart
/// Fluent2Page<void>(child: const FilePage())
/// ```
class Fluent2Page<T> extends Page<T> {
  /// A page with [child].
  const Fluent2Page({required this.child, super.key, super.name});

  /// The page's content.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _Fluent2PageRoute<T>(this);
}

/// The route of [Fluent2Page].
class _Fluent2PageRoute<T> extends PageRoute<T> with _Fluent2Push<T> {
  _Fluent2PageRoute(Fluent2Page<T> page) : super(settings: page);

  Fluent2Page<T> get _page => settings as Fluent2Page<T>;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: ColoredBox(
      color: Fluent2Layer.backgroundOf(context),
      child: _page.child,
    ),
  );

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  // Out under the next page unless it is a full-screen dialog, where that
  // page moves with a push of its own: Fluent 2's, or one it hands down.
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      (nextRoute is! PageRoute<T> || !nextRoute.fullscreenDialog) &&
      (nextRoute is _Fluent2Push ||
          (nextRoute is ModalRoute<T> &&
              nextRoute.delegatedTransition != null));

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      previousRoute is PageRoute && !fullscreenDialog;

  @override
  bool get maintainState => true;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}

// Fluent 2's push for a page route, from [fluent2PageTransitions] for the
// platform, rather than from the push a Material theme names.
mixin _Fluent2Push<T> on PageRoute<T> {
  PageTransitionsBuilder _pushAt(BuildContext? context) =>
      fluent2PageTransitions[context == null
          ? defaultTargetPlatform
          : RawPlatformScope.of(context)] ??
      const Fluent2PageTransitionsBuilder();

  @override
  Duration get transitionDuration =>
      _pushAt(navigator?.context).transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _pushAt(navigator?.context).reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _pushAt(navigator?.context).delegatedTransition;

  // The controller is made once: a push that changed with the platform takes
  // its durations here.
  @override
  TickerFuture didPush() {
    controller?.duration = transitionDuration;
    return super.didPush();
  }

  @override
  bool didPop(T? result) {
    controller?.reverseDuration = reverseTransitionDuration;
    return super.didPop(result);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _pushAt(context)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
