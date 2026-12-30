/// Puts the style of a component over that of the theme.
library;

import '../component_themes.dart';

/// Puts one style over another.
extension ExpressiveStyleLayers on ExpressiveComponentThemeData {
  /// The style [top] over this one. For each state, a value that is null in
  /// [top] comes from this style.
  ExpressiveComponentThemeData layeredUnder(
    ExpressiveComponentThemeData? top,
  ) => top == null ? this : ExpressiveComponentThemeData.layered([top, this]);
}
