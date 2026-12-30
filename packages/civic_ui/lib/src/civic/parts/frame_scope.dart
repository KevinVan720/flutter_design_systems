import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';

import '../theme.dart';

/// The space above and below the title in the top bar.
double civicHeaderInset(BuildContext context, TextStyle heading) {
  final fontSize = heading.fontSize ?? 19;
  final line =
      MediaQuery.textScalerOf(context).scale(fontSize) * (heading.height ?? 1);
  return math.max(CivicSpacing.s12, (CivicChromeMetrics.topBar - line) / 2);
}

/// Tells the top bar and the page where their content starts, beside the
/// navigation or in the centred frame.
class CivicFrameScope extends InheritedWidget {
  /// The frame for [child].
  const CivicFrameScope({
    super.key,
    required this.besideNavigation,
    this.barOverNavigation = false,
    this.pageWidth = CivicLayout.pageWidth,
    required super.child,
  });

  /// Whether the page is beside the navigation at the side.
  final bool besideNavigation;

  /// Whether the top bar is above the navigation at the side as well.
  final bool barOverNavigation;

  /// The width of the page's content in a wide window.
  final double pageWidth;

  /// The width of the page's content at [context]; [CivicLayout.pageWidth]
  /// without a frame.
  static double pageWidthOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CivicFrameScope>()
          ?.pageWidth ??
      CivicLayout.pageWidth;

  /// Whether the page at [context] is beside the navigation at the side.
  static bool besideNavigationOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CivicFrameScope>()
          ?.besideNavigation ??
      false;

  /// The space before the title in a top bar, in a window of [width].
  static double startOf(BuildContext context, double width) {
    final scope = context.dependOnInheritedWidgetOfExactType<CivicFrameScope>();
    final frame = scope?.pageWidth ?? CivicLayout.pageWidth;
    if (scope == null || !scope.besideNavigation) {
      return CivicLayout.frameInset(width, frame: frame);
    }
    return scope.barOverNavigation
        ? CivicLayout.frameInset(width, frame: frame)
        : CivicLayout.marginFor(width);
  }

  /// The space after the buttons in a top bar, in a window of [width].
  static double endOf(BuildContext context, double width) {
    final scope = context.dependOnInheritedWidgetOfExactType<CivicFrameScope>();
    return scope != null && scope.besideNavigation && !scope.barOverNavigation
        ? CivicLayout.marginFor(width)
        : CivicLayout.frameInset(
            width,
            frame: scope?.pageWidth ?? CivicLayout.pageWidth,
          );
  }

  @override
  bool updateShouldNotify(CivicFrameScope oldWidget) =>
      oldWidget.besideNavigation != besideNavigation ||
      oldWidget.barOverNavigation != barOverNavigation ||
      oldWidget.pageWidth != pageWidth;
}

/// Marks the place of a [CivicScaffold] for its top bar. A top bar there lines
/// up with the page; any other lines up with itself.
class CivicBarSlot extends InheritedWidget {
  /// The place for the top bar.
  const CivicBarSlot({super.key, required super.child});

  /// Whether [context] is in that place.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CivicBarSlot>() != null;

  @override
  bool updateShouldNotify(CivicBarSlot oldWidget) => false;
}

/// Marks a [CivicNavigationBar] that is at the side, not at the bottom.
class CivicRailScope extends InheritedWidget {
  /// The navigation in [child], with [leading] above its items.
  const CivicRailScope({super.key, this.leading, required super.child});

  /// Shown above the items.
  final Widget? leading;

  /// The [leading] at [context].
  static Widget? leadingOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CivicRailScope>()?.leading;

  /// Whether the navigation at [context] is at the side.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CivicRailScope>() != null;

  @override
  bool updateShouldNotify(CivicRailScope oldWidget) =>
      oldWidget.leading != leading;
}
