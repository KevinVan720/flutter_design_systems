import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'progress.dart' show AuroraSpinner;
import 'select.dart' show AuroraMenuRow;

/// What a list of options says while its search runs: a small spinner and its
/// word. Not exported.
Widget auroraSearching(BuildContext context) {
  final theme = AuroraTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    child: Row(
      children: [
        const ExcludeSemantics(child: AuroraSpinner(size: 16)),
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
/// option's row, on a grey piece while the keys are on it (the focus stays in the
/// field). Not exported.
Widget auroraSearchFailed(BuildContext context, RawSearchError error) {
  final theme = AuroraTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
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
            child: AuroraMenuRow(
              label: Text(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.hovered},
            ),
          ),
        ),
      ),
    ],
  );
}
