import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/relief.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'feedback.dart' show PolariscopeSpinner;
import 'field.dart' show PolariscopeMenuItem;

/// What a list of options says while its search runs: a small spinner and its
/// word.
Widget polariscopeSearching(BuildContext context) {
  final theme = PolariscopeTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    child: Row(
      children: [
        const ExcludeSemantics(child: PolariscopeSpinner(size: 18)),
        const Gap(10),
        Flexible(
          child: ReliefText(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.small.copyWith(color: theme.colors.inkSoft),
          ),
        ),
      ],
    ),
  );
}

/// What it says when the search failed: what happened, and Try again as an
/// option's row, tinted while the keys are on it (the focus stays in the field).
Widget polariscopeSearchFailed(BuildContext context, RawSearchError error) {
  final theme = PolariscopeTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
        child: ReliefText(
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
            child: PolariscopeMenuItem(
              label: words.retryButtonLabel,
              states: {if (error.focused) WidgetState.focused},
            ),
          ),
        ),
      ),
    ],
  );
}
