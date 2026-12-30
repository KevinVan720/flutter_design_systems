import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawStatusBarScrollToTop;

/// The room under the status bar, for the layer over which it lies: a tap on the status bar takes what [controller] scrolls to its top, as on an
/// iPhone, while nothing lies over that layer. It goes into a [Stack] that starts at the window's top, and takes no touch. Not exported.
class StatusBarTop extends StatelessWidget {
  /// Creates it.
  const StatusBarTop({super.key, required this.controller});

  /// What scrolls the list that answers.
  final ScrollController controller;

  @override
  Widget build(BuildContext context) => Positioned(
    top: 0,
    left: 0,
    right: 0,
    height: MediaQuery.paddingOf(context).top,
    // For the strip alone: a list in a menu of the bar must not find it.
    child: PrimaryScrollController(
      controller: controller,
      child: const RawStatusBarScrollToTop(child: SizedBox.expand()),
    ),
  );
}
