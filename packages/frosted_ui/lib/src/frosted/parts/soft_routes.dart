import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'face.dart';

/// The stiffness of the spring with which dialogs and sheets open and close, in
/// about a quarter of a second.
const double frostedRouteStiffness = 700;

/// What covers the page behind a dialog or a sheet: [color], with the page
/// blurred by [soften]. Both grow while it opens.
RawBarrierBuilder frostedSoftBarrier({
  required Color color,
  required double soften,
}) =>
    (context, animation) => IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final v = animation.value.clamp(0.0, 1.0);
          if (v <= .01) return const SizedBox.shrink();
          return RawBackdropBlur(
            sigma: v * soften,
            child: ColoredBox(
              color: color.withValues(alpha: color.a * v),
              child: const SizedBox.expand(),
            ),
          );
        },
      ),
    );

/// The same for a route, or null when [soften] is 0, as under Reduce
/// Transparency.
RawBarrierBuilder? _softBelow(Color color, double soften) =>
    soften > 0 ? frostedSoftBarrier(color: color, soften: soften) : null;

/// Shows the glass of [child] gradually while a panel opens
/// ([FrostedPresence]), or at once under Reduce Motion. [reach] is the part of
/// the [animation] after which it is complete. For Frosted's own components.
Widget frostedForming(
  Animation<double> animation,
  Widget child, {
  double reach = 1,
  Curve curve = Curves.linear,
}) => Builder(
  builder: (context) {
    final still =
        rawReduceMotionOf(context) ||
        FrostedMotion.of(context).base == Duration.zero;
    if (still) return FrostedPresence(value: 1, child: child);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) => FrostedPresence(
        value: curve.transform((animation.value / reach).clamp(0.0, 1.0)),
        child: child!,
      ),
    );
  },
);

/// Shows a panel at once under Reduce Motion instead of fading it in, because
/// glass can't be faded.
Widget _stillCuts(
  BuildContext context,
  Widget child,
  Widget Function() moving,
) => rawReduceMotionOf(context) ? child : moving();

/// The route of Frosted's dialogs, and of its sheets in a wide window
/// ([RawModalDialogRoute]). The page behind it is blurred by [soften].
class FrostedSoftDialogRoute<T> extends RawModalDialogRoute<T> {
  /// A route for the dialog of [builder].
  FrostedSoftDialogRoute({
    required double soften,
    required WidgetBuilder builder,
    super.barrierColor = const Color(0x66000000),
    super.barrierLabel,
    super.barrierDismissible,
    super.semanticLabel,
    super.isAlert,
    super.settings,
  }) : super(
         motion: const RawMotion.spring(
           dampingRatio: 1,
           stiffness: frostedRouteStiffness,
         ),
         barrierBuilder: _softBelow(barrierColor, soften),
         builder: (context, details) =>
             _Grow(presence: details.animation, child: builder(context)),
       );

  // The card's frost forms as it grows in and melts as it goes.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => frostedForming(
    animation,
    _stillCuts(
      context,
      child,
      () =>
          super.buildTransitions(context, animation, secondaryAnimation, child),
    ),
  );
}

/// The route of a sheet on a phone ([RawBottomSheetRoute]), which can be
/// dragged down to close it. The page behind it is blurred.
class FrostedSoftBottomSheetRoute<T> extends RawBottomSheetRoute<T> {
  /// A route for the sheet of [builder].
  FrostedSoftBottomSheetRoute({
    required double soften,
    required super.builder,
    super.snapSizes,
    super.barrierColor = const Color(0x66000000),
    super.barrierLabel,
    super.semanticLabel,
    super.settings,
  }) : super(
         // Over the navigation bar, as on every phone.
         coversNavigationBar: true,
         motion: const RawMotion.spring(
           dampingRatio: 1,
           stiffness: frostedRouteStiffness,
         ),
         barrierBuilder: _softBelow(barrierColor, soften),
       );

  // The sheet's frost forms in the first half of its rise and melts in the
  // last half of its fall: dragged part way down, it stays frosted.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => frostedForming(
    animation,
    reach: .5,
    _stillCuts(
      context,
      child,
      () =>
          super.buildTransitions(context, animation, secondaryAnimation, child),
    ),
  );
}

/// The route of a side sheet ([RawSideSheetRoute]). The page behind it is
/// blurred.
class FrostedSoftSideSheetRoute<T> extends RawSideSheetRoute<T> {
  /// A route for a side sheet.
  FrostedSoftSideSheetRoute({
    required double soften,
    required super.builder,
    super.edge,
    super.width,
    super.barrierColor = const Color(0x66000000),
    super.barrierLabel,
    super.semanticLabel,
  }) : super(
         motion: const RawMotion.spring(
           dampingRatio: 1,
           stiffness: frostedRouteStiffness,
         ),
         barrierBuilder: _softBelow(barrierColor, soften),
       );

  // The sheet's frost forms in the first half of its slide and melts in the
  // last half of its way out.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => frostedForming(
    animation,
    reach: .5,
    _stillCuts(
      context,
      child,
      () =>
          super.buildTransitions(context, animation, secondaryAnimation, child),
    ),
  );
}

/// Lets [child] grow a little while it opens. It isn't faded in, because glass
/// can't be.
class _Grow extends StatelessWidget {
  const _Grow({required this.presence, required this.child});

  final Animation<double> presence;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    child: child,
    builder: (context, child) {
      final v = presence.value;
      if (v <= 0) return const SizedBox.shrink();
      return Transform.scale(
        scale: .96 + .04 * v.clamp(0.0, 1.0),
        child: child,
      );
    },
  );
}
