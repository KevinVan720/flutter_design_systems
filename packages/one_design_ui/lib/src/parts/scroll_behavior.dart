import 'package:flutter/widgets.dart';

import '../scroll_physics.dart';
import '../theme/theme.dart';
import 'bar_reach.dart';
import 'stretch.dart';

/// How the scroll views of a [OneApp] scroll: what is on them stretches at
/// their ends, and a thin grey bar shows while the page moves.
///
/// {@category App}
class OneScrollBehavior extends ScrollBehavior {
  /// The look's own way to scroll.
  const OneScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const OneScrollPhysics();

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
      thumbColor: OneTheme.of(context).colors.ink.withValues(alpha: 0.24),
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

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => OneStretch(
    axis: axisDirectionToAxis(details.direction),
    child: OneBarReach(child: child),
  );
}
