/// Makes the text styles of a theme.
library;

import 'package:flutter/widgets.dart';

import '../../type.dart';
import '../themes/baked_theme.dart';

/// The text styles of a theme, which are the same for all.
@immutable
class ExpressiveBakedTextTheme {
  /// The text styles.
  const ExpressiveBakedTextTheme();
}

/// The text styles of a theme.
ExpressiveTextTheme expressiveResolveTextTheme(
  ExpressiveBakedTheme baked,
  Brightness brightness,
) => const ExpressiveTextTheme();
