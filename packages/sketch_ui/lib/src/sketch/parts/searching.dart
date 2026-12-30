/// What a list of options shows while it searches, and when the search has failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../display.dart' show SketchSpinner;
import '../theme.dart';
import 'menu.dart';

/// The line for a search that is running.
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

/// The line for a search that failed, with "Try again" as an option.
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
