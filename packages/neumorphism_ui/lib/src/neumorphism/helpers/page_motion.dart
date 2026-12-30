// The look's page change, on every platform: a page pushed over another fades up from the wall with a short travel
// from the reading end, the page under it holding still; a pop is the same change run back. No platform's own
// (Cupertino's full-width slide, the zoom) reaches a screen in this look: the look's routes and the router's pages
// both draw this one. A switch between top-level places (a side bar, a tab bar, a rail) is no route: it changes
// in place. On iOS, ui_core's swipe back stands round it: a finger from the leading edge takes the page back.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// How far a new page moves while it fades in.
const double neumorphicPageTravel = 16;

/// The transition of a page, [child], as far as [animation] is. With Reduce Motion the page doesn't move.
Widget neumorphicPageTransition(
  BuildContext context,
  Animation<double> animation,
  Widget child,
) => _PageStep(animation: animation, child: child);

/// Moves and fades a page.
class _PageStep extends StatefulWidget {
  const _PageStep({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_PageStep> createState() => _PageStepState();
}

class _PageStepState extends State<_PageStep> {
  CurvedAnimation? _eased;
  (Curve, Curve)? _curves;

  void _ease() {
    final motion = NeumorphicMotion.of(context);
    final curves = (motion.enter, motion.exit);
    if (_eased != null &&
        _curves == curves &&
        identical(_eased!.parent, widget.animation)) {
      return;
    }
    _eased?.dispose();
    _curves = curves;
    _eased = CurvedAnimation(
      parent: widget.animation,
      curve: curves.$1,
      reverseCurve: curves.$2,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ease();
  }

  @override
  void didUpdateWidget(_PageStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ease();
  }

  @override
  void dispose() {
    _eased?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = NeumorphicMotion.of(context).travel == Duration.zero;
    final toward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final eased = _eased!;
    return FadeTransition(
      opacity: still ? kAlwaysCompleteAnimation : eased,
      child: AnimatedBuilder(
        animation: eased,
        // A translation, not a slide by the page's share: the step is the same at 390 and at 1920.
        builder: (context, child) => Transform.translate(
          offset: Offset(
            still ? 0 : (1 - eased.value) * neumorphicPageTravel * toward,
            0,
          ),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Neumorphism's page transition for a [PageRoute] of the app, with the times of [motion].
class NeumorphicPageMotion extends PageTransitionsBuilder {
  /// The transition with [motion].
  const NeumorphicPageMotion([this.motion = NeumorphicMotion.look]);

  /// How long the transition takes.
  final NeumorphicMotion motion;

  @override
  Duration get transitionDuration => motion.travel;

  @override
  Duration get reverseTransitionDuration => motion.leave;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => neumorphicPageTransition(context, animation, child);
}

/// Neumorphism's page transition for every platform, for a `PageTransitionsTheme`. A new page takes [travel], and going
/// back takes [leave]. On iOS a swipe from the edge goes back.
Map<TargetPlatform, PageTransitionsBuilder> neumorphicPageTransitionBuilders({
  required Duration travel,
  required Duration leave,
}) {
  final motion = NeumorphicMotion(travel: travel, leave: leave);
  return rawSwipeBack({
    for (final platform in TargetPlatform.values)
      platform: NeumorphicPageMotion(motion),
  });
}

/// Neumorphism's page transition for the platform of this device.
PageTransitionsBuilder neumorphicPageMotionHere(NeumorphicMotion motion) =>
    defaultTargetPlatform == TargetPlatform.iOS
    ? SwipeBackPageTransitionsBuilder(NeumorphicPageMotion(motion))
    : NeumorphicPageMotion(motion);

/// The stiffness of a spring that comes to a stop in [settle], for the routes of ui_core.
double neumorphicRouteStiffness(Duration settle) {
  final seconds = settle.inMicroseconds / Duration.microsecondsPerSecond;
  final omega = 6 / (seconds < .001 ? .001 : seconds);
  return omega * omega;
}
