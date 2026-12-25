import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// How the scroll views of a [BacklitApp] scroll: with a thin quiet bar on a
/// desktop, which shows while the page moves, and with Android's stretch at
/// its ends.
///
/// {@category App}
class BacklitScrollBehavior extends ScrollBehavior {
  /// The look's own way to scroll.
  const BacklitScrollBehavior();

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
      thumbColor: BacklitTheme.of(context).colors.ink.withValues(alpha: 0.24),
      thickness: 5,
      radius: const Radius.circular(4),
      crossAxisMargin: 3,
      mainAxisMargin: 3,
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
