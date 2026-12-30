/// The shapes of rows.
library;

import '../shape.dart';
import '../states.dart' show ExpressivePressShapes;
import '../internal/tokens/list_tokens.g.dart';

/// The shapes of a row in each state, from the theme's [shapes].
ExpressivePressShapes expressiveListItemPressShapes(
  ExpressiveShapes shapes,
) => ExpressivePressShapes(
  shape: shapes.of(ExpressiveListTokens.itemContainerExpressiveShape),
  hovered: shapes.of(ExpressiveListTokens.itemHoveredContainerExpressiveShape),
  focused: shapes.of(ExpressiveListTokens.itemFocusedContainerExpressiveShape),
  pressed: shapes.of(ExpressiveListTokens.itemPressedContainerExpressiveShape),
);
