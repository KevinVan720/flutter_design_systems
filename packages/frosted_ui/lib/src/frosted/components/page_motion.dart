import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Frosted's page transition for every platform, for the `PageTransitionsTheme`
/// of a `MaterialApp`, whose own pages then open as Frosted's do.
///
/// A [FrostedPage] and a [FrostedPageRoute] have it already.
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     pageTransitionsTheme: const PageTransitionsTheme(
///       builders: frostedPageTransitions,
///     ),
///   ),
///   builder: (context, child) =>
///       FrostedTheme(data: FrostedThemeData.opal(), child: child!),
///   home: home,
/// )
/// ```
///
/// On iOS a page can still be dragged back from the edge.
const Map<TargetPlatform, PageTransitionsBuilder> frostedPageTransitions =
    <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: FrostedPageMotion(),
      TargetPlatform.fuchsia: FrostedPageMotion(),
      // iOS's swipe back from the leading edge, round Frosted's push.
      TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(FrostedPageMotion()),
      TargetPlatform.linux: FrostedPageMotion(),
      TargetPlatform.macOS: FrostedPageMotion(),
      TargetPlatform.windows: FrostedPageMotion(),
    };

/// Frosted's page transition: a page fades in while it moves [travel] from the
/// end to its place, and the page below stays still. A full-screen dialog comes
/// from below. Going back is the reverse.
///
/// Under Reduce Motion pages change at once. On iOS [frostedPageTransitions]
/// adds the drag back from the edge.
class FrostedPageMotion extends PageTransitionsBuilder {
  /// Frosted's page transition.
  const FrostedPageMotion();

  /// How far a page moves.
  static const double travel = 24;

  /// How long a page takes to open.
  static const Duration duration = Duration(milliseconds: 300);

  /// How long a page takes to close.
  static const Duration reverseDuration = Duration(milliseconds: 250);

  @override
  Duration get transitionDuration => duration;

  @override
  Duration get reverseTransitionDuration => reverseDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _PageSettle(
      animation: animation,
      rise: route.fullscreenDialog,
      child: child,
    );
  }
}

/// Fades a page in or out and moves it, by [animation].
class _PageSettle extends StatelessWidget {
  const _PageSettle({
    required this.animation,
    required this.rise,
    required this.child,
  });

  final Animation<double> animation;
  final bool rise;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final moves = FrostedMotion.of(context).moves;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        if (t >= 1) return child!;
        // Under Reduce Motion a page comes and goes as a cut.
        if (!moves) return child!;
        final eased = Curves.easeOutCubic.transform(t);
        final shift = (1 - eased) * FrostedPageMotion.travel;
        return Opacity(
          opacity: Curves.easeOut.transform(math.min(1, t / .6)),
          child: Transform.translate(
            offset: rise ? Offset(0, shift) : Offset(rtl ? -shift : shift, 0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
