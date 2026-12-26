/// The lines a list under a field says for itself: nothing found, still
/// looking, the search failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import '../tokens.dart';
import 'caps.dart';
import 'common.dart';

/// An option's space in a field's list: its text on the field's.
EdgeInsetsGeometry retroDesktopOptionPadding(RetroDesktopThemeData t) =>
    EdgeInsetsDirectional.fromSTEB(
      8 * t.density.horizontal,
      RetroDesktopSpacing.s8,
      RetroDesktopSpacing.s8,
      RetroDesktopSpacing.s8,
    );

/// Says in the list that no option fits, on the line an option's text takes.
Widget retroDesktopNoMatches(BuildContext context) {
  final t = RetroDesktopTheme.of(context);
  return _listWide(
    Padding(
      padding: retroDesktopOptionPadding(t),
      child: Text(
        RawWidgetsLocalizations.of(context).noResultsLabel,
        style: t.textTheme.body.copyWith(color: t.colors.textSecondary),
      ),
    ),
  );
}

// A line said in the list stands as wide as the list's options would, the field's width, at its start; not just as wide
// as its words.
Widget _listWide(Widget line) => Align(
  alignment: AlignmentDirectional.centerStart,
  heightFactor: 1,
  child: line,
);

/// Says in the list that the search is still finding options, as the text
/// that none match are said.
Widget retroDesktopSearching(BuildContext context) {
  final t = RetroDesktopTheme.of(context);
  return _listWide(
    Padding(
      padding: retroDesktopOptionPadding(t),
      child: Text(
        RawWidgetsLocalizations.of(context).loadingLabel,
        style: t.textTheme.body.copyWith(color: t.colors.textSecondary),
      ),
    ),
  );
}

/// Says in the list that the search failed, then a "Try again" row drawn as an
/// option is: lit while the keys are on it, run by Enter or a press.
Widget retroDesktopSearchFailed(BuildContext context, RawSearchError failed) {
  final t = RetroDesktopTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: retroDesktopOptionPadding(t),
        child: ExcludeSemantics(
          child: Text(
            words.searchFailedMessage,
            style: t.textTheme.body.copyWith(color: t.colors.textSecondary),
          ),
        ),
      ),
      Semantics(
        button: true,
        onTap: failed.retry,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: failed.retry,
            child: retroDesktopHighlightRow(
              context,
              highlighted: failed.focused,
              shape: const RoundedRectangleBorder(),
              padding: retroDesktopOptionPadding(t),
              child: RetroDesktopCaps(Text(words.retryButtonLabel)),
            ),
          ),
        ),
      ),
    ],
  );
}
