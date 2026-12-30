import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPageRouteTimes, RawPlatformScope;

import '../theme.dart';
import 'page_motion.dart';

/// A page of a router in Frosted: [child] on the theme's background, with
/// Frosted's page transition.
///
/// A [FrostedScaffold] in it has the back button. On iOS the page can be
/// dragged back from the edge, and under Reduce Motion it opens at once.
///
/// Return it from the page builder of your router, with its key.
///
/// ```dart
/// Navigator(pages: [FrostedPage<void>(name: 'account', child: AccountPage())], onDidRemovePage: (page) {})
/// ```
class FrostedPage<T> extends Page<T> {
  /// A page with [child].
  const FrostedPage({
    required this.child,
    this.maintainState = true,
    this.fullscreenDialog = false,
    super.key,
    super.name,
  });

  /// What is on the page, usually a [FrostedScaffold].
  final Widget child;

  /// Whether the page keeps its state while another covers it.
  final bool maintainState;

  /// Whether it is a full-screen dialog, which comes from below and has a close
  /// button instead of a back button.
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) => _FrostedPageRoute<T>(this);
}

/// A route for [Navigator.push], with the page of [builder] on the theme's
/// background and Frosted's page transition.
///
/// On iOS the page can be dragged back from the edge, and under Reduce Motion
/// it opens at once. For the pages of a router use [FrostedPage].
///
/// ```dart
/// Navigator.of(context).push(FrostedPageRoute<void>(builder: (context) => const AccountPage()))
/// ```
class FrostedPageRoute<T> extends PageRoute<T>
    with RawPageRouteTimes<T>, _FrostedPush<T> {
  /// A route with the page of [builder].
  FrostedPageRoute({
    required this.builder,
    super.settings,
    this.maintainState = true,
    super.fullscreenDialog,
    super.allowSnapshotting,
  });

  /// Builds the page, usually a [FrostedScaffold].
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  @override
  Widget buildContent(BuildContext context) =>
      _onBackground(context, builder(context));

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

// Painted apart from the page, so that what changes on the page leaves what its
// glass shows as it was.
Widget _onBackground(BuildContext context, Widget page) => ColoredBox(
  color: context.frostedTheme.colorScheme.background,
  child: RepaintBoundary(child: page),
);

// A route that reads its page on every build, so a page updated in place
// (same key, new child) shows its new content.
class _FrostedPageRoute<T> extends PageRoute<T>
    with RawPageRouteTimes<T>, _FrostedPush<T> {
  _FrostedPageRoute(FrostedPage<T> page) : super(settings: page);

  FrostedPage<T> get _page => settings as FrostedPage<T>;

  @override
  Widget buildContent(BuildContext context) =>
      _onBackground(context, _page.child);

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}

// Frosted's page route: its content ([buildContent]) in a route scope for
// screen readers, pushed by [frostedPageTransitions] for the platform in force
// ([RawPlatformScope.of]).
mixin _FrostedPush<T> on RawPageRouteTimes<T> {
  /// The page.
  Widget buildContent(BuildContext context);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: buildContent(context),
  );

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  // Out under the next page unless it is a full-screen dialog, where that
  // page moves with a push of its own: Frosted's, or one it hands down.
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      (nextRoute is! PageRoute<T> || !nextRoute.fullscreenDialog) &&
      (nextRoute is _FrostedPush ||
          (nextRoute is ModalRoute<T> &&
              nextRoute.delegatedTransition != null));

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      previousRoute is PageRoute && !fullscreenDialog;

  // The controller is made once: a push that changed with the platform takes
  // its duration here, and RawPageRouteTimes gives it the way back.
  @override
  TickerFuture didPush() {
    controller?.duration = transitionDuration;
    return super.didPush();
  }

  PageTransitionsBuilder _pushAt(BuildContext? context) =>
      frostedPageTransitions[context == null
          ? defaultTargetPlatform
          : RawPlatformScope.of(context)] ??
      const FrostedPageMotion();

  @override
  Duration get motionDuration => _pushAt(navigator?.context).transitionDuration;

  @override
  Duration get reverseMotionDuration =>
      _pushAt(navigator?.context).reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _pushAt(navigator?.context).delegatedTransition;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _pushAt(context)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
