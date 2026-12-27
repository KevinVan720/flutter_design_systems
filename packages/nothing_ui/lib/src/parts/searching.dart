import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'dots.dart';
import 'select.dart' show NothingMenuRow;

/// What a list of options says while its search runs: dots at work and a
/// word. Not exported.
Widget nothingSearching(BuildContext context) {
  final theme = NothingTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
    child: Row(
      children: [
        ExcludeSemantics(
          child: NothingDotsAtWork(
            dot: 3.5,
            gap: 2.5,
            color: theme.colors.inkMuted,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
          ),
        ),
      ],
    ),
  );
}

/// What it says when the search failed: what happened, and Try again as an
/// option's row, a pill while the keys are on it (the focus stays in the field). Not
/// exported.
Widget nothingSearchFailed(BuildContext context, RawSearchError error) {
  final theme = NothingTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 6),
        child: Text(
          words.searchFailedMessage,
          style: theme.textTheme.secondary.copyWith(
            color: theme.colors.inkMuted,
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
            child: NothingMenuRow(
              label: Text(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.focused},
            ),
          ),
        ),
      ),
    ],
  );
}
