/// The sizes of the bars and the navigation.
library;

import 'theme.dart';

/// The sizes of the bars and the navigation, without the device's safe area.
abstract final class CivicChromeMetrics {
  /// The least height of the top bar, without the line under it.
  static const double topBar = 56;

  /// The line under the top bar.
  static const double topBarRule = 6;

  /// The least height of the navigation at the bottom.
  static const double navigationBar = 64;

  /// The width of the narrow navigation at the side, from [CivicLayout.medium]
  /// to [CivicLayout.expanded].
  static const double navigationRail = 96;

  /// The least height of an item in the narrow navigation at the side.
  static const double railPlace = 72;

  /// The width of the navigation at the side, from [CivicLayout.expanded].
  static const double sideNavigation = CivicLayout.sideNavigationWidth;
}
