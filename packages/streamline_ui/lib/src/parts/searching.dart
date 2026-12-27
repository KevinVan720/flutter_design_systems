// What a list of options says while its search runs, and when it failed. Internal.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart';
import 'menus.dart' show StreamlineMenuItem;
import 'status.dart' show StreamlineSpinner;

/// The ring of lamps and its word.
Widget streamlineSearching(BuildContext context) {
  final theme = StreamlineTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        const ExcludeSemantics(child: StreamlineSpinner(size: 22)),
        const Gap(10),
        Flexible(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.small.copyWith(color: theme.colors.inkSoft),
          ),
        ),
      ],
    ),
  );
}

/// What happened, and Try again as an option's row, lit while the keys are on
/// it: the focus stays in the field.
Widget streamlineSearchFailed(BuildContext context, RawSearchError error) {
  final theme = StreamlineTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: Text(
          words.searchFailedMessage,
          style: theme.textTheme.small.copyWith(color: theme.colors.inkSoft),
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
            child: StreamlineMenuItem(
              label: words.retryButtonLabel,
              states: const {},
              highlighted: error.focused,
            ),
          ),
        ),
      ),
    ],
  );
}
