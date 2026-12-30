// What a list of options says while its search runs, and when it failed. Internal.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'progress.dart' show PixelSpinner;
import 'select.dart' show PixelMenuRow;

/// What a list of options shows while it searches: a spinner and a text.
Widget pixelSearching(BuildContext context) {
  final theme = PixelTheme.of(context);
  final grid = PixelGrid.of(context);
  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: grid.art(6),
      vertical: grid.art(3),
    ),
    child: Row(
      children: [
        const ExcludeSemantics(child: PixelSpinner()),
        const PixelGapX(4),
        Expanded(
          child: pixelLabel(
            Text(RawWidgetsLocalizations.of(context).loadingLabel),
            style: theme.textTheme.caption,
            color: theme.colors.textMuted,
          ),
        ),
      ],
    ),
  );
}

/// What a list of options shows when its search failed, with a row to try
/// again. The focus stays in the field.
Widget pixelSearchFailed(
  BuildContext context,
  RawSearchError error, {
  PixelStyle? style,
}) {
  final theme = PixelTheme.of(context);
  final grid = PixelGrid.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.symmetric(
          horizontal: grid.art(6),
          vertical: grid.art(3),
        ),
        child: pixelLabel(
          Text(words.searchFailedMessage),
          style: theme.textTheme.caption,
          color: theme.colors.textMuted,
          maxLines: null,
        ),
      ),
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: error.retry,
            child: PixelMenuRow(
              label: Text(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.focused},
              style: style,
            ),
          ),
        ),
      ),
    ],
  );
}
