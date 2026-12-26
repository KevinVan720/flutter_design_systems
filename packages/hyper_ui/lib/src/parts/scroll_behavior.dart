import 'package:flutter/widgets.dart';

import '../scroll_physics.dart';
import '../theme/theme.dart';

/// How the scroll views of a [HyperApp] scroll: their ends give way like a
/// spring, and a thin grey bar shows while the page moves.
///
/// {@category App}
class HyperScrollBehavior extends ScrollBehavior {
  /// The look's own way to scroll.
  const HyperScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const HyperScrollPhysics();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final desktop = switch (getPlatform(context)) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };
    return RawScrollbar(
      controller: details.controller,
      thumbColor: HyperTheme.of(context).colors.wash.withValues(alpha: 0.2),
      thickness: desktop ? 5 : 3.6,
      radius: const Radius.circular(3),
      crossAxisMargin: 3,
      mainAxisMargin: 3,
      minThumbLength: 36,
      // Only a pointer takes it.
      interactive: desktop,
      child: child,
    );
  }

  // The list itself gives way.
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
