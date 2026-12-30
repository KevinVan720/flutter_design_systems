import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// How the scroll views of a [SpectrumApp] scroll: with a thin scroll bar on a
/// desktop, and with a stretch at the ends on Android.
///
/// {@category App}
class SpectrumScrollBehavior extends ScrollBehavior {
  /// The way that Spectrum scrolls.
  const SpectrumScrollBehavior();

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
      thumbColor: SpectrumTheme.of(context).colors.gray[500],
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
