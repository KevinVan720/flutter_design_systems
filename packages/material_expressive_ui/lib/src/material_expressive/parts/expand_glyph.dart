import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/expanded_list_tokens.g.dart';
import '../internal/tokens/list_tokens.g.dart';
import '../internal/tokens/x_small_icon_button_tokens.g.dart';
import '../motion.dart';
import '../theme.dart';

/// An accordion's and an opening table row's chevron: `expand_more` in a round container that turns
/// a half turn open, its container `surface` → `surfaceContainer`.
class ExpressiveExpandGlyph extends StatelessWidget {
  /// The chevron of a row that is [expanded] or not.
  const ExpressiveExpandGlyph({required this.expanded, super.key});

  /// Whether what is inside shows.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    return ExpressiveSpringColor(
      value: c.role(
        expanded
            ? ExpressiveExpandedListTokens
                  .expandedItemTrailingIconContainerColor
            : ExpressiveExpandedListTokens
                  .collapsedItemTrailingIconContainerColor,
      ),
      motion: ExpressiveListItemBehavior.colorMotion,
      builder: (context, fill, _) => DecoratedBox(
        decoration: ShapeDecoration(
          shape: t.shapes.of(ExpressiveExpandedListTokens.trailingIconShape),
          color: fill,
        ),
        child: SizedBox.square(
          dimension: ExpressiveXSmallIconButtonTokens.containerHeight,
          child: ExpressiveSpringValue(
            value: expanded ? 0.5 : 0,
            motion: ExpressiveMotionKey.defaultSpatial,
            builder: (context, turns, _) => Transform.rotate(
              angle: turns * math.pi * 2,
              child: ExpressiveGlyph(
                RawGlyph.expand,
                size: ExpressiveListTokens.itemTrailingIconExpressiveSize,
                color: c.role(
                  expanded
                      ? ExpressiveExpandedListTokens
                            .expandedItemTrailingIconIconColor
                      : ExpressiveExpandedListTokens
                            .collapsedItemTrailingIconIconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('expanded', value: expanded, ifTrue: 'expanded'),
    );
  }
}
