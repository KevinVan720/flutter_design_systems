import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../ground.dart';
import 'routes.dart';
import 'sheet.dart';

/// A page for go_router with Minimal's page transition. Return it from a `pageBuilder` with `key: state.pageKey`.
///
/// ```dart
/// MinimalPage<void>(key: const ValueKey('habit'), child: const HabitPage())
/// ```
class MinimalPage<T> extends Page<T> {
  /// A page with [child].
  const MinimalPage({
    required this.child,
    this.background = MinimalBackground.surface,
    super.key,
    super.name,
  });

  /// What it holds.
  final Widget child;

  /// What the page stands on. On [MinimalBackground.media] its components use the dark colours.
  final MinimalBackground background;

  @override
  Route<T> createRoute(BuildContext context) => _MinimalPageRoute<T>(this);
}

/// A route with Minimal's page transition, for `Navigator.push`, as `MaterialPageRoute` is for Material.
///
/// ```dart
/// Navigator.of(context).push(MinimalPageRoute<void>(builder: (context) => const BookPage()))
/// ```
class MinimalPageRoute<T> extends PageRoute<T>
    with RawPageRouteTimes<T>, _MinimalPush<T> {
  /// A route to the page of [builder].
  MinimalPageRoute({
    required this.builder,
    super.settings,
    super.requestFocus,
    this.maintainState = true,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.barrierDismissible,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  @override
  Widget buildContent(BuildContext context) => builder(context);

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

/// The route of a [MinimalPage].
class _MinimalPageRoute<T> extends PageRoute<T>
    with RawPageRouteTimes<T>, _MinimalPush<T> {
  _MinimalPageRoute(MinimalPage<T> page) : super(settings: page);

  MinimalPage<T> get _page => settings as MinimalPage<T>;

  @override
  Widget buildContent(BuildContext context) =>
      _page.background == MinimalBackground.surface
      ? _page.child
      : MinimalBackgroundScope(
          background: _page.background,
          child: _page.child,
        );

  @override
  bool get maintainState => true;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}

// A Minimal page route: Minimal's push from [minimalPageTransitions] for the
// platform, and what a Material page route does round it (the page a route
// scope to a screen reader, no barrier, the page under it moving only for a
// page that moves with it).
mixin _MinimalPush<T> on RawPageRouteTimes<T> {
  /// Builds the page.
  @protected
  Widget buildContent(BuildContext context);

  /// Whether a screen reader takes it as a new screen. Override it with false for a route that changes only a part of
  /// the screen.
  bool get includeRouteSemantics => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      // A full-screen dialog comes in over the page, which stays still; a
      // page moves under another Minimal page, or under one that hands it a
      // transition of its own (a Material or a Cupertino page).
      (nextRoute is! PageRoute<dynamic> || !nextRoute.fullscreenDialog) &&
      (nextRoute is _MinimalPush ||
          (nextRoute is ModalRoute<dynamic> &&
              nextRoute.delegatedTransition != null));

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      previousRoute is PageRoute && !fullscreenDialog;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final page = buildContent(context);
    return includeRouteSemantics
        ? Semantics(scopesRoute: true, explicitChildNodes: true, child: page)
        : page;
  }

  PageTransitionsBuilder get _push =>
      minimalPageTransitions[defaultTargetPlatform] ??
      const MinimalPageTransitions();

  @override
  Duration get motionDuration => _push.transitionDuration;

  @override
  Duration get reverseMotionDuration => _push.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _push.delegatedTransition;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      // The platform in force (RawPlatformScope): iOS's swipe back where it
      // is iOS.
      (minimalPageTransitions[RawPlatformScope.of(context)] ??
              const MinimalPageTransitions())
          .buildTransitions<T>(
            this,
            context,
            animation,
            secondaryAnimation,
            child,
          );
}

/// A sheet from the bottom for go_router. Return it from a `pageBuilder` with `key: state.pageKey`, in a route with the
/// root navigator as its `parentNavigatorKey`.
///
/// ```dart
/// MinimalSheetPage<void>(key: const ValueKey('new-habit'), child: const NewHabitPage())
/// ```
class MinimalSheetPage<T> extends Page<T> {
  /// A sheet with [child].
  const MinimalSheetPage({
    required this.child,
    this.drawer = false,
    this.dialogFrom = 600,
    super.key,
    super.name,
  });

  /// What it holds, usually a [MinimalScaffold].
  final Widget child;

  /// Whether it reaches the edges of the screen. Otherwise there is a gap around it.
  final bool drawer;

  /// The width of a window from which it stands in the middle; null keeps it at the bottom.
  final double? dialogFrom;

  @override
  Route<T> createRoute(BuildContext context) => MinimalBottomSheet.pageRoute<T>(
    context: context,
    settings: this,
    floating: !drawer,
    dialogFrom: dialogFrom,
    builder: (_) => child,
  );
}
