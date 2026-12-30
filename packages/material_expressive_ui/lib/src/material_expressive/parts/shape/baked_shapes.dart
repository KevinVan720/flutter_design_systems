/// Makes the shapes of a theme from its values.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../shape.dart';
import '../themes/baked_theme.dart';
import '../../internal/tokens/token_types.g.dart';

export '../../internal/tokens/shape_tokens.g.dart' show ExpressiveShapeTokens;

/// The corners of a theme, from small to large.
@immutable
class ExpressiveBakedShapes {
  /// The corners for each size.
  const ExpressiveBakedShapes({
    required this.extraSmall,
    required this.small,
    required this.medium,
    required this.large,
    required this.largeIncreased,
    required this.extraLarge,
    required this.extraLargeIncreased,
    required this.extraExtraLarge,
  });

  /// The extra small corners.
  final ExpressiveCornersToken extraSmall;

  /// The small corners.
  final ExpressiveCornersToken small;

  /// The medium corners.
  final ExpressiveCornersToken medium;

  /// The large corners.
  final ExpressiveCornersToken large;

  /// The corners between large and extra large.
  final ExpressiveCornersToken largeIncreased;

  /// The extra large corners.
  final ExpressiveCornersToken extraLarge;

  /// The corners between extra large and the largest.
  final ExpressiveCornersToken extraLargeIncreased;

  /// The largest corners.
  final ExpressiveCornersToken extraExtraLarge;
}

/// Material's own corners.
const ExpressiveBakedShapes expressiveComposeDefaultShapes =
    ExpressiveBakedShapes(
      extraSmall: ExpressiveShapeTokens.cornerExtraSmall,
      small: ExpressiveShapeTokens.cornerSmall,
      medium: ExpressiveShapeTokens.cornerMedium,
      large: ExpressiveShapeTokens.cornerLarge,
      largeIncreased: ExpressiveShapeTokens.cornerLargeIncreased,
      extraLarge: ExpressiveShapeTokens.cornerExtraLarge,
      extraLargeIncreased: ExpressiveShapeTokens.cornerExtraLargeIncreased,
      extraExtraLarge: ExpressiveShapeTokens.cornerExtraExtraLarge,
    );

/// One corner, as a length or a part of the shorter side.
ExpressiveCornerSize _cornerSizeOf(ExpressiveCornerToken corner) =>
    switch (corner) {
      ExpressiveCornerDp(:final dp) => ExpressiveCornerSize.dp(dp),
      ExpressiveCornerPercent(:final percent) => ExpressiveCornerSize.fraction(
        percent / 100,
      ),
    };

/// The [corners] as a border.
ExpressiveCornerBorder _cornerBorderOf(ExpressiveCornersToken corners) =>
    ExpressiveCornerBorder(
      topStart: _cornerSizeOf(corners.topStart),
      topEnd: _cornerSizeOf(corners.topEnd),
      bottomEnd: _cornerSizeOf(corners.bottomEnd),
      bottomStart: _cornerSizeOf(corners.bottomStart),
      keepsBody: true,
    );

/// The corners of a theme as ui_core's [RawShapeScheme].
RawShapeScheme expressiveResolveShapeScheme(ExpressiveBakedTheme baked) {
  final s = baked.shapes;
  double dp(ExpressiveCornersToken corners) => switch (corners.topStart) {
    ExpressiveCornerDp(:final dp) => dp,
    ExpressiveCornerPercent() => 0,
  };
  return RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: dp(s.extraSmall),
      small: dp(s.small),
      medium: dp(s.medium),
      large: dp(s.large),
      extraLarge: dp(s.extraLarge),
    ),
  );
}

/// The shapes of a theme, the same in light and dark mode.
ExpressiveShapes expressiveResolveShapes(
  ExpressiveBakedTheme baked,
  Brightness brightness,
) {
  final s = baked.shapes;
  return ExpressiveShapes(
    none: const ExpressiveCornerBorder(),
    extraSmall: _cornerBorderOf(s.extraSmall),
    small: _cornerBorderOf(s.small),
    medium: _cornerBorderOf(s.medium),
    large: _cornerBorderOf(s.large),
    largeIncreased: _cornerBorderOf(s.largeIncreased),
    extraLarge: _cornerBorderOf(s.extraLarge),
    extraLargeIncreased: _cornerBorderOf(s.extraLargeIncreased),
    extraExtraLarge: _cornerBorderOf(s.extraExtraLarge),
    full: _cornerBorderOf(ExpressiveShapeTokens.cornerFull),
  );
}
