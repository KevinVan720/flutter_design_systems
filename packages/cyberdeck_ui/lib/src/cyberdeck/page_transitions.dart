/// How a new page appears in Cyberpunk.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The page transition of Cyberpunk, for a `PageTransitionsTheme` of Material.
///
/// ```dart
/// ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: cyberdeckPageTransitions))
/// ```
class CyberdeckPageTransitionsBuilder extends PageTransitionsBuilder {
  /// The transition in the time [motion].
  const CyberdeckPageTransitionsBuilder({this.motion = _travel});

  /// Its duration and its curve; [RawMotion.none] changes the page at once.
  final RawMotion motion;

  /// How far the new page moves.
  static const double travel = 20;

  /// The cut at the corner of the new page.
  static const double cut = 40;

  @override
  Duration get transitionDuration => RawMotion.durationOf(motion);

  @override
  Duration get reverseTransitionDuration => RawMotion.durationOf(motion);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curve = RawMotion.curveOf(motion);
    return _CutIn(
      animation: curve == Curves.linear
          ? animation
          : animation.drive(CurveTween(curve: curve)),
      rises: route.fullscreenDialog,
      child: child,
    );
  }
}

const RawMotion _travel = RawMotion.timed(
  duration: Duration(milliseconds: 220),
  curve: Curves.linear,
);

/// The page transition for every platform, in the time [travel].
///
/// ```dart
/// PageTransitionsTheme(builders: cyberdeckPageTransitionsOf(RawMotion.none))
/// ```
Map<TargetPlatform, PageTransitionsBuilder> cyberdeckPageTransitionsOf(
  RawMotion travel,
) {
  if (travel == _travel) return cyberdeckPageTransitions;
  final cut = CyberdeckPageTransitionsBuilder(motion: travel);
  return {
    TargetPlatform.android: cut,
    TargetPlatform.fuchsia: cut,
    TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(cut),
    TargetPlatform.linux: cut,
    TargetPlatform.macOS: cut,
    TargetPlatform.windows: cut,
  };
}

// The page change of the theme above the route's navigator, on [platform] (for its timing alone, none).
PageTransitionsBuilder _builderAt(
  NavigatorState? navigator, [
  TargetPlatform? platform,
]) {
  final travel = navigator == null
      ? _travel
      : CyberdeckTheme.of(navigator.context).motion.travel;
  return cyberdeckPageTransitionsOf(travel)[platform] ??
      CyberdeckPageTransitionsBuilder(motion: travel);
}

/// The page transition for every platform, for a `PageTransitionsTheme`. On iOS a swipe from the edge goes back.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: cyberdeckPageTransitions)))
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> cyberdeckPageTransitions = {
  TargetPlatform.android: CyberdeckPageTransitionsBuilder(),
  TargetPlatform.fuchsia: CyberdeckPageTransitionsBuilder(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    CyberdeckPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: CyberdeckPageTransitionsBuilder(),
  TargetPlatform.macOS: CyberdeckPageTransitionsBuilder(),
  TargetPlatform.windows: CyberdeckPageTransitionsBuilder(),
};

class _CutIn extends StatelessWidget {
  const _CutIn({
    required this.animation,
    required this.rises,
    required this.child,
  });

  final Animation<double> animation;
  final bool rises;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (rawReduceMotionOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final edge = CyberdeckTheme.of(context).colors.fillEdge;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final p = animation.value;
        if (p >= 1) return child!;
        const travel = CyberdeckPageTransitionsBuilder.travel;
        final left = travel * (1 - p);
        final offset = rises ? Offset(0, left) : Offset(rtl ? -left : left, 0);
        return CustomPaint(
          foregroundPainter: _EdgePainter(p, rises, rtl, edge),
          child: ClipPath(
            clipper: _CutClipper(p, rises, rtl),
            child: Transform.translate(offset: offset, child: child),
          ),
        );
      },
    );
  }
}

// The region a page shows at [p]: everything past its leading edge, the
// edge's top (or, rising, its start) corner cut.
Path _cutPath(Size size, double p, bool rises, bool rtl) {
  const c = CyberdeckPageTransitionsBuilder.cut;
  final w = size.width;
  final h = size.height;
  if (rises) {
    final e = (h + c) * (1 - p) - c;
    return Path()
      ..moveTo(0, e + c)
      ..lineTo(c, e)
      ..lineTo(w - c, e)
      ..lineTo(w, e + c)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
  }
  final e = (w + c) * (1 - p) - c;
  final path = Path()
    ..moveTo(e, c)
    ..lineTo(e + c, 0)
    ..lineTo(w, 0)
    ..lineTo(w, h)
    ..lineTo(e, h)
    ..close();
  if (!rtl) return path;
  return path.transform(
    (Matrix4.identity()
          ..translateByDouble(w, 0, 0, 1)
          ..scaleByDouble(-1, 1, 1, 1))
        .storage,
  );
}

class _CutClipper extends CustomClipper<Path> {
  const _CutClipper(this.p, this.rises, this.rtl);

  final double p;
  final bool rises;
  final bool rtl;

  @override
  Path getClip(Size size) => _cutPath(size, p, rises, rtl);

  @override
  bool shouldReclip(_CutClipper old) =>
      old.p != p || old.rises != rises || old.rtl != rtl;
}

class _EdgePainter extends CustomPainter {
  const _EdgePainter(this.p, this.rises, this.rtl, this.color);

  final double p;
  final bool rises;
  final bool rtl;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0) return;
    canvas.drawPath(
      _cutPath(size, p, rises, rtl),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = CyberdeckMetrics.ruleWidth * 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.p != p || old.rises != rises || old.rtl != rtl || old.color != color;
}

/// A page with the transition of Cyberpunk, for `Navigator.pages` or a router.
///
/// ```dart
/// Navigator(pages: [CyberdeckPage(child: home)], onDidRemovePage: (page) {})
/// ```
class CyberdeckPage<T> extends Page<T> {
  /// A page with [child].
  const CyberdeckPage({
    required this.child,
    this.fullscreenDialog = false,
    super.key,
    super.name,
  });

  /// The content.
  final Widget child;

  /// Whether it comes from below, as a full-screen dialog.
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) => _CyberdeckPageRoute<T>(this);
}

/// A route with the transition of Cyberpunk, for [Navigator.push]. On iOS a swipe from the edge goes back.
///
/// ```dart
/// Navigator.of(context).push(CyberdeckPageRoute<void>(builder: (context) => const Text('detail')))
/// ```
class CyberdeckPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A route to what [builder] makes.
  CyberdeckPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
    this.maintainState = true,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  PageTransitionsBuilder get _builder => _builderAt(navigator);

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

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
    child: builder(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _builderAt(
    navigator,
    RawPlatformScope.of(context),
  ).buildTransitions<T>(this, context, animation, secondaryAnimation, child);

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

class _CyberdeckPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  _CyberdeckPageRoute(CyberdeckPage<T> page)
    : super(settings: page, fullscreenDialog: page.fullscreenDialog);

  PageTransitionsBuilder get _builder => _builderAt(navigator);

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
    scopesRoute: true,
    explicitChildNodes: true,
    child: (settings as CyberdeckPage<T>).child,
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _builderAt(
    navigator,
    RawPlatformScope.of(context),
  ).buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
