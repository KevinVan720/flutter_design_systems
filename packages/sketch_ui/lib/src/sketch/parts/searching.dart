/// What a list of options says while its search runs, and when it failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../display.dart' show SketchSpinner;
import '../theme.dart';
import 'menu.dart';

/// A search on its way: a small spinner and its word.
Widget sketchSearching(BuildContext context) {
  final theme = SketchTheme.of(context);
  return Padding(
    padding: const EdgeInsets.all(SketchSpacing.medium),
    child: Row(
      children: [
        const ExcludeSemantics(child: SketchSpinner(size: 16)),
        const SizedBox(width: SketchSpacing.small),
        Flexible(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.bodySmall.copyWith(
              color: theme.colors.textMuted,
            ),
          ),
        ),
      ],
    ),
  );
}

/// A search that failed: what happened, and Try again as an option's row, marked
/// while the keys are on it (the focus stays in the field).
Widget sketchSearchFailed(BuildContext context, RawSearchError error) {
  final theme = SketchTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          SketchSpacing.medium,
          SketchSpacing.medium,
          SketchSpacing.medium,
          SketchSpacing.small,
        ),
        child: Text(
          words.searchFailedMessage,
          style: theme.textTheme.bodySmall.copyWith(
            color: theme.colors.textMuted,
          ),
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
            child: SketchMenuRow(
              label: words.retryButtonLabel,
              highlighted: error.focused,
              focused: error.focused,
            ),
          ),
        ),
      ),
    ],
  );
}
