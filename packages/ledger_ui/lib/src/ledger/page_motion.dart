import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Ledger's page transition: the new page fades in and rises a little.
///
/// [LedgerPageRoute] has it already. For a `MaterialPageRoute` or another one, put [ledgerPageTransitions] into the
/// app's theme; on iOS it keeps the swipe back, which this class alone doesn't.
///
/// ```dart
/// const PageTransitionsTheme(builders: {TargetPlatform.android: LedgerPageTransitions()})
/// ```
class LedgerPageTransitions extends PageTransitionsBuilder {
  /// Ledger's page transition.
  const LedgerPageTransitions();

  /// How far a new page rises.
  static const double rise = LedgerSpacing.s8;

  @override
  Duration get transitionDuration => LedgerMotion.standard.baseDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _Leaf(animation: animation, child: child);
}

/// [LedgerPageTransitions] for every platform, with the swipe back on iOS.
///
/// ```dart
/// ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: ledgerPageTransitions))
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> ledgerPageTransitions = {
  TargetPlatform.android: LedgerPageTransitions(),
  TargetPlatform.fuchsia: LedgerPageTransitions(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(LedgerPageTransitions()),
  TargetPlatform.linux: LedgerPageTransitions(),
  TargetPlatform.macOS: LedgerPageTransitions(),
  TargetPlatform.windows: LedgerPageTransitions(),
};

/// [child], fading in and rising.
class _Leaf extends StatelessWidget {
  const _Leaf({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (LedgerMotion.isReduced(context)) return child;
    final laid = animation.drive(
      CurveTween(curve: LedgerMotion.of(context).baseCurve),
    );
    return FadeTransition(
      opacity: laid,
      child: AnimatedBuilder(
        animation: laid,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, LedgerPageTransitions.rise * (1 - laid.value)),
          child: child,
        ),
        child: child,
      ),
    );
  }
}
