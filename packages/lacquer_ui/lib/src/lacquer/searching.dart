/// What a list of options shows while it searches, and when the search failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart' show LacquerSpinner;
import 'text_field.dart' show LacquerMenuRow;
import 'theme.dart';

/// The line for a search that is running.
Widget lacquerSearching(BuildContext context) {
  final theme = LacquerTheme.of(context);
  return Padding(
    padding: const EdgeInsets.all(LacquerSpacing.medium),
    child: Row(
      children: [
        const ExcludeSemantics(child: LacquerSpinner(size: 16)),
        const SizedBox(width: LacquerSpacing.small),
        Flexible(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.secondary,
          ),
        ),
      ],
    ),
  );
}

/// The line for a search that failed, with "Try again" as an option.
Widget lacquerSearchFailed(BuildContext context, RawSearchError error) {
  final theme = LacquerTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          LacquerSpacing.medium,
          LacquerSpacing.medium,
          LacquerSpacing.medium,
          LacquerSpacing.small,
        ),
        child: Text(
          words.searchFailedMessage,
          style: theme.textTheme.secondary,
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
            child: LacquerMenuRow(
              label: Text(words.retryButtonLabel),
              highlighted: error.focused,
            ),
          ),
        ),
      ),
    ],
  );
}
