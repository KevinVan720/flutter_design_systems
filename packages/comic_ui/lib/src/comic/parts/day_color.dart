import 'package:flutter/painting.dart';

import '../theme.dart';

/// The opacity of a day that can't be chosen.
const double comicUnofferedDayTint = .4;

/// The colour of a day that can't be chosen.
Color comicUnofferedDayColor(ComicColors colors) =>
    colors.text.withValues(alpha: comicUnofferedDayTint);
