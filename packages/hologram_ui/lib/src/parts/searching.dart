import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'feedback.dart' show HologramSpinner;
import 'menu.dart' show HologramMenuRow;

/// What a list shows while its search runs: a small progress ring and a text.
/// Not exported.
Widget hologramSearching(BuildContext context) {
  final theme = HologramTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        const ExcludeSemantics(child: HologramSpinner(size: 18)),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        ),
      ],
    ),
  );
}

/// What a list shows when its search failed: a text, and a row to try again.
/// Not exported.
Widget hologramSearchFailed(BuildContext context, RawSearchError error) {
  final theme = HologramTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
            child: HologramMenuRow(
              label: Text(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.focused},
            ),
          ),
        ),
      ),
    ],
  );
}
