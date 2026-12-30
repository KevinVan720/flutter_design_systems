import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// How the scroll views of an [AntApp] scroll: with a thin scroll bar on a
/// desktop, and with a stretch at the ends on Android.
///
/// {@category App}
class AntScrollBehavior extends ScrollBehavior {
  /// The way that Ant Design scrolls.
  const AntScrollBehavior();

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
      thumbColor: AntTheme.of(context).colors.textQuaternary,
      thickness: 6,
      radius: const Radius.circular(3),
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
