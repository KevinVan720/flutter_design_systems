import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The smallest height of a row, which follows the density of the theme but is
/// never less than a tap target.
double frostedRowHeight(BuildContext context, double height) => context
    .frostedTheme
    .density
    .height(height, least: FrostedBreakpoints.hitTargetOf(context));
