/// What a floating list says while a search runs, and when it failed.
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

/// What the suggestions say while a search runs: a small spinner and
/// "Loading".
Widget brutalSearching(BuildContext context) => _searchLine(
  context,
  const BrutalSpinner(size: 16),
  RawWidgetsLocalizations.of(context).loadingLabel,
);

/// What the suggestions say when a search failed: the failure, then "Try
/// again" as a row, highlighted while the keys are on it (ui_core moves them there on
/// Down), run by Enter or a press.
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
