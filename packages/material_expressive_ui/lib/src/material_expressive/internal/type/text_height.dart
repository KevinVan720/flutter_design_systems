/// The line heights of a text.
library;

import 'package:flutter/widgets.dart';

import 'font_metrics.g.dart';

/// The [style] and the height behaviour with which a text is as high as in
/// Compose. Give both to the `Text`.
(TextStyle, TextHeightBehavior) expressiveTextLayout(TextStyle style) {
  final height = style.height;
  const font =
      ExpressiveRobotoFlexMetrics.ascent +
      ExpressiveRobotoFlexMetrics.descent +
      ExpressiveRobotoFlexMetrics.lineGap;
  if (height == null || height >= font) return (style, _applied);
  return (
    style.copyWith(leadingDistribution: TextLeadingDistribution.proportional),
    _fontEdges,
  );
}

const TextHeightBehavior _applied = TextHeightBehavior(
  leadingDistribution: TextLeadingDistribution.even,
);

const TextHeightBehavior _fontEdges = TextHeightBehavior(
  applyHeightToFirstAscent: false,
  applyHeightToLastDescent: false,
);
