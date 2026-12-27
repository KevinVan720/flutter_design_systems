// What a list that is searched says while it looks, and when that failed.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../feedback.dart';
import '../select.dart';
import '../theme.dart';

/// Says, in the list's panel, that a search is looking.
Widget keycapSearching(BuildContext context) {
  final theme = KeycapTheme.of(context);
  return SizedBox(
    height: theme.controlHeight - KeycapSpacing.tight,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.medium),
      child: Row(
        children: [
          const ExcludeSemantics(child: KeycapSpinner(size: 16)),
          const SizedBox(width: KeycapSpacing.small),
          Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.body.copyWith(color: theme.colors.textMuted),
          ),
        ],
      ),
    ),
  );
}

/// Says, in the list's panel, that a search failed, over a row to try
/// again, lit while the keys are on it.
Widget keycapSearchFailed(BuildContext context, RawSearchError error) {
  final theme = KeycapTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // ui_core's node already says the failure.
      ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            KeycapSpacing.medium,
            KeycapSpacing.small,
            KeycapSpacing.medium,
            KeycapSpacing.tight,
          ),
          child: Text(
            words.searchFailedMessage,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.dangerText,
            ),
          ),
        ),
      ),
      // The keys reach it from the field (Down), never by Tab.
      ExcludeFocus(
        child: RawButton(
          onPressed: error.retry,
          semanticLabel: words.retryButtonLabel,
          excludeSemantics: true,
          builder: (context, states, _) => KeycapMenuRow(
            label: Text(words.retryButtonLabel),
            height: theme.controlHeight - KeycapSpacing.tight,
            leading: keycapGlyph(context, KeycapGlyph.retry),
            highlighted:
                error.focused ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed),
          ),
        ),
      ),
    ],
  );
}
