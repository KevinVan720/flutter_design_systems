/// What a list of options says while its search runs, and when it failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../feedback.dart' show ClaySpinner;
import '../theme.dart';
import 'menu.dart';

/// A search on its way: a small spinner and its word.
Widget claySearching(BuildContext context) {
  final theme = ClayTheme.of(context);
  return Padding(
    padding: const EdgeInsets.all(ClaySpacing.medium),
    child: Row(
      children: [
        const ExcludeSemantics(child: ClaySpinner(size: 16)),
        const SizedBox(width: ClaySpacing.small),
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

/// A search that failed: what happened, and Try again as an option row, marked
/// while the keys are on it (the focus stays in the field).
Widget claySearchFailed(BuildContext context, RawSearchError error) {
  final theme = ClayTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          ClaySpacing.medium,
          ClaySpacing.medium,
          ClaySpacing.medium,
          ClaySpacing.small,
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
            child: ClayMenuRow(
              label: Text(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.focused},
            ),
          ),
        ),
      ),
    ],
  );
}
