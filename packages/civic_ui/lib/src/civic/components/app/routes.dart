import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A page for a router such as go_router, with Civic's page transition.
///
/// ```dart
/// Navigator(
///   pages: [
///     const CivicPage<void>(key: ValueKey('home'), child: PermitsHome()),
///     if (permit != null)
///       const CivicPage<void>(key: ValueKey('permit'), child: PermitPage()),
///   ],
///   onDidRemovePage: (page) => setState(() => permit = null),
/// )
/// ```
class CivicPage<T> extends Page<T> {
  /// A page with [child].
  const CivicPage({required this.child, super.key, super.name});

  /// The page's content.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => CivicPageRoute<T>(
    settings: this,
    builder: (context) {
      // The route keeps its first page; a router updating it in place (a
      // new query) hands a new one, read here.
      final page = ModalRoute.of(context)?.settings;
      return page is CivicPage ? page.child : child;
    },
  );
}

/// A page over the whole app, for a task such as filling in a form.
/// [CivicTopBar.autoLeading] gives it a close button instead of a back button.
///
/// ```dart
/// Navigator(
///   pages: [
///     const CivicPage<void>(key: ValueKey('home'), child: PermitsHome()),
///     if (applying)
///       const CivicSheetPage<void>(key: ValueKey('apply'), child: ApplyPage()),
///   ],
///   onDidRemovePage: (page) => setState(() => applying = false),
/// )
/// ```
class CivicSheetPage<T> extends Page<T> {
  /// A page over the app, with [child].
  const CivicSheetPage({
    required this.child,
    this.drawer = false,
    super.key,
    super.name,
  });

  /// The page's content.
  final Widget child;

  /// Has no effect: Civic always shows a whole page.
  final bool drawer;

  @override
  Route<T> createRoute(BuildContext context) => CivicPageRoute<T>(
    settings: this,
    fullscreenDialog: true,
    builder: (context) {
      final page = ModalRoute.of(context)?.settings;
      return RawRoutePresentationScope(
        presentation: RawRoutePresentation.sheet,
        child: page is CivicSheetPage ? page.child : child,
      );
    },
  );
}

/// A page with Civic's transition, a short fade without movement. [CivicApp]
/// uses it for its own pages; use it for a page you push.
///
/// On iOS a swipe from the edge goes back, except with `fullscreenDialog`.
///
/// ```dart
/// Navigator.of(context).push(
///   CivicPageRoute<void>(builder: (context) => const PermitPage()),
/// )
/// ```
class CivicPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A page that [builder] builds.
  CivicPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
    this.maintainState = true,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  /// The duration of the transition to the page.
  static const Duration forward = Duration(milliseconds: 240);

  /// The duration of the transition back.
  static const Duration reverse = Duration(milliseconds: 200);

  @override
  Duration get motionDuration => forward;

  @override
  Duration get reverseMotionDuration => reverse;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: ColoredBox(
      color: context.civicTheme.background,
      child: builder(context),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => RawPlatformScope.of(context) == TargetPlatform.iOS
      ? const SwipeBackPageTransitionsBuilder(
          CivicPageTransitions(),
        ).buildTransitions(this, context, animation, secondaryAnimation, child)
      : _civicPageChange(context, animation, child);
}

// The ground covers the page left over the first third; the words come in
// over the rest. Driven tweens, not curved animations: nothing to dispose
// when the change is rebuilt.
final Animatable<double> _cover = CurveTween(curve: const Interval(0, 1 / 3));
final Animatable<double> _words = CurveTween(
  curve: const Interval(1 / 3, 1, curve: Curves.easeOut),
);

// Civic's page change over [animation]: the ground, then the words.
Widget _civicPageChange(
  BuildContext context,
  Animation<double> animation,
  Widget child,
) => Stack(
  fit: StackFit.expand,
  children: [
    FadeTransition(
      opacity: animation.drive(_cover),
      child: ColoredBox(color: context.civicTheme.background),
    ),
    FadeTransition(opacity: animation.drive(_words), child: child),
  ],
);

/// Civic's page transition for a `MaterialApp`. Set it as the
/// `pageTransitionsTheme` of the Material theme.
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     pageTransitionsTheme: const PageTransitionsTheme(
///       builders: civicPageTransitions,
///     ),
///   ),
///   builder: (context, child) => CivicTheme(data: theme, child: child!),
///   home: const PermitsHome(),
/// )
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> civicPageTransitions = {
  TargetPlatform.android: CivicPageTransitions(),
  TargetPlatform.fuchsia: CivicPageTransitions(),
  // iOS's swipe back from the screen's edge, round Civic's page change.
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(CivicPageTransitions()),
  TargetPlatform.linux: CivicPageTransitions(),
  TargetPlatform.macOS: CivicPageTransitions(),
  TargetPlatform.windows: CivicPageTransitions(),
};

/// Civic's page transition for one platform; [civicPageTransitions] has it for
/// all of them.
class CivicPageTransitions extends PageTransitionsBuilder {
  /// Civic's page transition.
  const CivicPageTransitions();

  @override
  Duration get transitionDuration => CivicPageRoute.forward;

  @override
  Duration get reverseTransitionDuration => CivicPageRoute.reverse;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _civicPageChange(context, animation, child);
}
