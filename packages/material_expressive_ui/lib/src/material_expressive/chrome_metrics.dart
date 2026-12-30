/// Sizes of bars, buttons, sheets and margins.
library;

import 'internal/tokens/tokens.g.dart';
import 'spacing.dart';

/// The sizes of bars, floating action buttons, sheets and margins, in logical
/// pixels.
abstract final class ExpressiveChromeMetrics {
  // Every value is a reference to the generated tokens (pinned Compose
  // material3 1.5.0): a token from the jar (internal/tokens/), a
  // spacing step (spec/spacing.json) or a value Compose sets in component
  // code (behavior.yaml). Nothing here types a dp but the one window
  // breakpoint, which no Compose material3 source states (below);
  // test/tokens_test.dart holds the two corner radii to the shape keys
  // their tokens name.

  /// The height of the navigation bar, without the space for the system's own
  /// bar.
  static const double navBarHeight =
      ExpressiveNavigationBarTokens.containerHeight;

  /// The size of a destination's icon.
  static const double navIconSize =
      ExpressiveNavigationBarVerticalItemTokens.iconSize;

  /// The width of the mark on the selected destination.
  static const double navIndicatorWidth =
      ExpressiveNavigationBarVerticalItemTokens.activeIndicatorWidth;

  /// The height of the mark on the selected destination.
  static const double navIndicatorHeight =
      ExpressiveNavigationBarVerticalItemTokens.activeIndicatorHeight;

  /// The width of the navigation rail without labels.
  static const double railWidth =
      ExpressiveNavigationRailCollapsedTokens.containerWidth;

  /// The window width from which there is a navigation rail.
  static const double railMinWindowWidth = 600;

  /// The window width from which the rail shows its labels beside the icons.
  static const double expandedRailMinWindowWidth = 1200;

  /// The width and height of the floating action button.
  static const double fabSize = ExpressiveFabBaselineTokens.containerHeight;

  /// The corner radius of the floating action button.
  static const double fabCornerRadius = ExpressiveShapeTokens.cornerValueLarge;

  /// The space between the floating action button and the edge of the screen or
  /// the bottom bar.
  static const double fabMargin = ExpressiveScaffoldBehavior.fabSpacing;

  /// The height that the floating action button takes above the bar, with its
  /// space.
  static const double fabClearance = fabSize + fabMargin;

  /// The margin of a page on a phone.
  static const double margin = ExpressiveSpacing.s16;

  /// The radius of the top corners of a bottom sheet.
  static const double sheetCornerRadius =
      ExpressiveShapeTokens.cornerValueExtraLarge;

  /// The width of a sheet's drag handle.
  static const double sheetHandleWidth =
      ExpressiveSheetBottomTokens.dockedDragHandleWidth;

  /// The height of a sheet's drag handle.
  static const double sheetHandleHeight =
      ExpressiveSheetBottomTokens.dockedDragHandleHeight;

  /// The space above and below a sheet's drag handle.
  static const double sheetHandlePadding =
      ExpressiveSheetDefaultsBehavior.dragHandleVerticalPadding;

  /// The part of the screen's height that a partly open sheet takes.
  static const double sheetPartialHeightFraction =
      ExpressiveBottomSheetBehavior.partialHeightFraction;

  /// The opacity of the colour that dims the page behind a sheet or a dialog.
  static const double scrimOpacity = ExpressiveScrimTokens.containerOpacity;
}
