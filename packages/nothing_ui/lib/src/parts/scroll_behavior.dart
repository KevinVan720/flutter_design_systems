import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// How the scroll views of an [NothingApp] scroll: with a thin grey bar on a
/// desktop, which shows while the page moves, and with Android's stretch at
/// its ends.
///
/// {@category App}
class NothingScrollBehavior extends ScrollBehavior {
  /// The look's own way to scroll.
  const NothingScrollBehavior();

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
      thumbColor: NothingTheme.of(context).colors.ink.withValues(alpha: 0.24),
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
