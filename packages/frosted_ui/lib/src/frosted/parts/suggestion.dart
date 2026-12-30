import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';
import '../theme.dart';

/// The text style of a suggestion after the text of a field: the same text in a
/// paler colour.
TextStyle frostedSuggestionStyle(FrostedThemeData t) => TextStyle(
  color: t.colorScheme.textSecondary.withValues(
    alpha: t.colorScheme.textSecondary.a * .72,
  ),
);

/// The button that accepts the suggestion in a text field: the Tab key, or a
/// small round button on a phone.
Widget frostedSuggestionButton(BuildContext context, VoidCallback take) =>
    _Take(take: take);

class _Take extends StatelessWidget {
  const _Take({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    final scaler = MediaQuery.textScalerOf(context);
    // No taller than a line of the text.
    final height = math.min(20.0, scaler.scale(16) * 1.2);
    final words = t.textTheme.labelSmall
        .at(11)
        .semibold
        .c(t.colorScheme.textSecondary);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 7),
          child: Container(
            height: height,
            constraints: BoxConstraints(minWidth: touch ? 34 : 0),
            padding: EdgeInsets.symmetric(horizontal: touch ? 9 : 7),
            decoration: RawBoxDecoration(
              color: t.glass.fillHigh,
              borderRadius: BorderRadius.circular(
                touch ? height / 2 : t.corner(RawCorner.small, 6),
              ),
              border: Border.all(
                color: t.glass.edge,
                width: FrostedStrokes.hairline,
              ),
              boxShadow: t.shadows.raised,
            ),
            child: Center(
              widthFactor: 1,
              child: touch
                  ? FrostedGlyph(
                      RawGlyph.forward,
                      size: 13,
                      color: t.colorScheme.textPrimary,
                    )
                  : Text('Tab', style: words, textScaler: TextScaler.noScaling),
            ),
          ),
        ),
      ),
    );
  }
}
