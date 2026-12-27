import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// How the scroll views of a [WeApp] scroll: with a thin grey bar on a
/// desktop, which shows while the page moves, and with Android's stretch at
/// its ends.
///
/// {@category App}
class WeScrollBehavior extends ScrollBehavior {
  /// The look's own way to scroll.
  const WeScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => RawScrollbar(
      controller: details.controller,
      thumbColor: WeTheme.of(context).colors.inkOff,
      thickness: 6,
      radius: const Radius.circular(3),
      crossAxisMargin: 2,
      mainAxisMargin: 2,
      minThumbLength: 32,
      child: child,
    ),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.android => StretchingOverscrollIndicator(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    ),
    _ => child,
  };
}
