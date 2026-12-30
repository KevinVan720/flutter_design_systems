import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'progress.dart';
import 'select.dart';

/// What a list shows while its options are loading.
Widget nothingOptionsLoading(BuildContext context) {
  final theme = NothingTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        const ExcludeSemantics(child: NothingSpinner(size: 16)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
          ),
        ),
      ],
    ),
  );
}

/// What a list shows when its options couldn't be loaded, with a row that tries
/// again.
Widget nothingOptionsFailed(
  BuildContext context,
  RawSearchError error, {
  NothingStyle? style,
}) {
  final theme = NothingTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        child: Text(
          words.searchFailedMessage,
          style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
        ),
      ),
      // The focus stays in the field: the arrow keys come here from there.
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
              style: style,
            ),
          ),
        ),
      ),
    ],
  );
}
