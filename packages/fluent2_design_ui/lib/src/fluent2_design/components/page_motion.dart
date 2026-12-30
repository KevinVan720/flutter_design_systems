import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Fluent's page transitions for each platform, for a `PageTransitionsTheme`.
/// On iOS they keep the swipe back from the screen's edge.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: fluent2PageTransitions)), home: home)
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> fluent2PageTransitions = {
  TargetPlatform.android: Fluent2PageTransitionsBuilder(),
  TargetPlatform.fuchsia: Fluent2PageTransitionsBuilder(),
  // iOS's swipe back from the screen's edge, round Fluent's push.
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    Fluent2PageTransitionsBuilder(),
  ),
  TargetPlatform.linux: Fluent2PageTransitionsBuilder(),
  TargetPlatform.macOS: Fluent2PageTransitionsBuilder(),
  TargetPlatform.windows: Fluent2PageTransitionsBuilder(),
};

/// Fluent's page transition: the new page fades in and slides 20 pixels from
/// the end, or up from below for a full-screen dialog. With reduced motion the
/// change is immediate.
///
/// [fluent2PageTransitions] uses it for every platform.
///
/// ```dart
/// PageTransitionsTheme(builders: {TargetPlatform.android: Fluent2PageTransitionsBuilder(), TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(Fluent2PageTransitionsBuilder())})
/// ```
class Fluent2PageTransitionsBuilder extends PageTransitionsBuilder {
  /// Fluent's page transition.
  const Fluent2PageTransitionsBuilder();

  @override
  Duration get transitionDuration => Fluent2Motion.gentle;

  @override
  Duration get reverseTransitionDuration => Fluent2Motion.normal;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => Fluent2PageTransition(
    animation: animation,
    rises: route.fullscreenDialog,
    child: child,
  );
}

/// Fluent's page transition as a widget, for a route you build yourself.
///
/// ```dart
/// PageRouteBuilder<void>(transitionDuration: Fluent2Motion.gentle, reverseTransitionDuration: Fluent2Motion.normal, pageBuilder: (context, animation, secondary) => const FilePage(), transitionsBuilder: (context, animation, secondary, child) => Fluent2PageTransition(animation: animation, child: child))
/// ```
class Fluent2PageTransition extends StatelessWidget {
  /// Moves [child] with [animation].
  const Fluent2PageTransition({
    required this.animation,
    required this.child,
    this.rises = false,
    super.key,
  });

  /// How far a page slides, in logical pixels.
  static const double travel = 20;

  /// The route's animation, from 0 (hidden) to 1 (shown).
  final Animation<double> animation;

  /// Whether the page comes from below instead of from the end.
  final bool rises;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Fluent2Motion.on(context)) {
      return AnimatedBuilder(
        animation: animation,
        builder: (context, page) => Opacity(
          opacity: switch (animation.status) {
            AnimationStatus.forward || AnimationStatus.completed => 1,
            AnimationStatus.reverse || AnimationStatus.dismissed => 0,
          },
          child: page,
        ),
        child: child,
      );
    }
    // In t, so it decelerates in and, run back, accelerates out
    // (decelerateMid run backwards is accelerateMid).
    final progress = animation.drive(
      CurveTween(curve: Fluent2Theme.of(context).motion.decelerateMid),
    );
    final from = rises
        ? const Offset(0, travel)
        : Offset(
            Directionality.of(context) == TextDirection.rtl ? -travel : travel,
            0,
          );
    return AnimatedBuilder(
      animation: progress,
      builder: (context, page) =>
          Transform.translate(offset: from * (1 - progress.value), child: page),
      child: FadeTransition(opacity: progress, child: child),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Animation<double>>('animation', animation))
      ..add(FlagProperty('rises', value: rises, ifTrue: 'rises'));
  }
}
