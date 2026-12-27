// What a list that is searched says while it looks, when that failed, and when nothing
// fits.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../feedback.dart';
import '../menus.dart';
import '../theme.dart';

/// A suggestion's row with its text on the field's: the plate's inset and
/// the row's padding come to the well's ([ApplianceSpacing.medium]).
const ApplianceStyle applianceOnTheWords = ApplianceStyle(
  padding: WidgetStatePropertyAll(
    EdgeInsets.symmetric(
      horizontal: ApplianceSpacing.medium - ApplianceSpacing.tight,
    ),
  ),
);

/// Says, in the list's own plate, that nothing fits the text typed.
Widget applianceNothing(BuildContext context, String words) {
  final theme = ApplianceTheme.of(context);
  return SizedBox(
    height: theme.controlHeight,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: ApplianceSpacing.medium),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          words,
          style: theme.textTheme.body.copyWith(color: theme.colors.textMuted),
        ),
      ),
    ),
  );
}

/// Says, in the list's plate, that a search is looking: a small ring
/// turning beside the text. ui_core reads it as the loading word.
Widget applianceSearching(BuildContext context) {
  final theme = ApplianceTheme.of(context);
  return SizedBox(
    height: theme.controlHeight,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: ApplianceSpacing.medium),
      child: Row(
        children: [
          const ApplianceProgressRing(
            size: ApplianceSpacing.regular,
            stroke: ApplianceSpacing.nudge,
          ),
          const SizedBox(width: ApplianceSpacing.small),
          Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.body.copyWith(color: theme.colors.textMuted),
          ),
        ],
      ),
    ),
  );
}

/// Says, in the list's plate, that a search failed, over a row to try
/// again: the list's one row, lit while the keys are on it.
Widget applianceSearchFailed(BuildContext context, RawSearchError error) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // ui_core's node already says the failure.
      ExcludeSemantics(
        child: applianceNothing(context, words.searchFailedMessage),
      ),
      // The keys reach it from the field (Down), never by Tab.
      ExcludeFocus(
        child: RawButton(
          onPressed: error.retry,
          semanticLabel: words.retryButtonLabel,
          excludeSemantics: true,
          builder: (context, states, _) => ApplianceMenuRow(
            style: applianceOnTheWords,
            label: Text(words.retryButtonLabel),
            states: {...states, if (error.focused) WidgetState.focused},
          ),
        ),
      ),
    ],
  );
}
