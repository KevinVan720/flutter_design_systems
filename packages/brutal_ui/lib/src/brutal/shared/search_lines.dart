/// What an open list shows while a search runs and after it failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../feedback.dart';
import '../menu.dart';
import '../theme.dart';
import 'glyph_slot.dart';

// A search's line where the rows would stand: [lead], then [words].
Widget _searchLine(BuildContext context, Widget lead, String words) {
  final theme = BrutalTheme.of(context);
  return SizedBox(
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.all(BrutalSpacing.medium),
      child: Row(
        children: [
          lead,
          const SizedBox(width: BrutalSpacing.medium),
          Expanded(child: Text(words, style: theme.textTheme.secondary)),
        ],
      ),
    ),
  );
}

/// A small spinner and the text "Loading", while a search runs.
Widget brutalSearching(BuildContext context) => _searchLine(
  context,
  const BrutalSpinner(size: 16),
  RawWidgetsLocalizations.of(context).loadingLabel,
);

/// The error and "Try again" as a row that can be chosen, after a search failed.
Widget brutalSearchFailed(BuildContext context, RawSearchError failed) {
  final theme = BrutalTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _searchLine(
        context,
        brutalGlyph(
          context,
          RawGlyph.error,
          size: 16,
          color: theme.colors.danger,
        ),
        words.searchFailedMessage,
      ),
      SizedBox(
        height: theme.borderWidth,
        child: ColoredBox(color: theme.colors.foreground),
      ),
      MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: failed.retry,
          child: BrutalMenuRow(
            label: Text(words.retryButtonLabel),
            icon: brutalGlyph(context, BrutalGlyph.retry),
            states: {if (failed.focused) WidgetState.focused},
          ),
        ),
      ),
    ],
  );
}
