import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'panel.dart';

/// The text in a list while a search still runs, "Loading". For Frosted's own
/// components.
Widget frostedSearching(BuildContext context) {
  final t = context.frostedTheme;
  return Padding(
    padding: const EdgeInsets.all(FrostedSpacing.s24),
    child: Text(
      RawWidgetsLocalizations.of(context).loadingLabel,
      textAlign: TextAlign.center,
      style: t.textTheme.titleMedium.c(t.colorScheme.textTertiary),
    ),
  );
}

/// The text in a list when a search has failed, with a button to try again. For
/// Frosted's own components.
Widget frostedSearchFailed(BuildContext context, RawSearchError failure) {
  final t = context.frostedTheme;
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          FrostedSpacing.s24,
          FrostedSpacing.s24,
          FrostedSpacing.s24,
          FrostedSpacing.s12,
        ),
        child: Text(
          words.searchFailedMessage,
          textAlign: TextAlign.center,
          style: t.textTheme.titleMedium.c(t.colorScheme.textTertiary),
        ),
      ),
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: failure.retry,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: failure.retry,
          child: FrostedPanelRow(
            label: Text(words.retryButtonLabel),
            checkable: false,
            states: {if (failure.focused) WidgetState.focused},
          ),
        ),
      ),
    ],
  );
}
