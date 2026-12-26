/// What a list of options says while it is searched for, when nothing is found
/// and when the search failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../feedback.dart' show StudioSpinner;
import '../select.dart';
import '../theme.dart';

/// [words] where the options would stand.
Widget studioNothing(BuildContext context, String words) {
  final theme = StudioTheme.of(context);
  return SizedBox(
    height: RawControlBox.grownHeight(
      context,
      theme.controlHeight,
      theme.textTheme.body,
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        start:
            StudioSpacing.medium +
            StudioSpacing.hair -
            StudioMetrics.recessInset,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          words,
          style: theme.textTheme.body.copyWith(
            color: theme.colors.onDisplayMuted,
          ),
        ),
      ),
    ),
  );
}

/// A search on its way: a small ring of lamps and its word.
Widget studioSearching(BuildContext context) {
  final theme = StudioTheme.of(context);
  return SizedBox(
    height: RawControlBox.grownHeight(
      context,
      theme.controlHeight,
      theme.textTheme.body,
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        start:
            StudioSpacing.medium +
            StudioSpacing.hair -
            StudioMetrics.recessInset,
      ),
      child: Row(
        children: [
          const ExcludeSemantics(child: StudioSpinner(size: 16)),
          const SizedBox(width: StudioSpacing.small),
          Flexible(
            child: Text(
              RawWidgetsLocalizations.of(context).loadingLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.body.copyWith(
                color: theme.colors.onDisplayMuted,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A search that failed: what happened, and Try again as an option, its words
/// lit while the keys are on it (the keyboard stays in the field).
Widget studioSearchFailed(BuildContext context, RawSearchError error) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      studioNothing(context, words.searchFailedMessage),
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
            child: StudioMenuRow(
              label: Text(words.retryButtonLabel),
              highlighted: error.focused,
            ),
          ),
        ),
      ),
    ],
  );
}
