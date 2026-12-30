/// What a list shows while it searches, and when that failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/feedback.dart';
import '../theme.dart';
import 'menu.dart';

/// What a list shows while it searches.
class TermSearching extends StatelessWidget {
  /// A list that says [text].
  const TermSearching({super.key, required this.text});

  /// The text.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final cw = context.termGrid.cellWidth;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: cw),
      child: Row(
        children: [
          const TermSpinner(),
          SizedBox(width: cw),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.dimStyle,
            ),
          ),
        ],
      ),
    );
  }
}

/// What a list shows when the search failed, with a row to try again.
class TermSearchFailed extends StatelessWidget {
  /// A list that says [text].
  const TermSearchFailed({
    super.key,
    required this.error,
    required this.text,
    required this.retryText,
  });

  /// What failed, and how to try again.
  final RawSearchError error;

  /// The text.
  final String text;

  /// The label of the row that tries again.
  final String retryText;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final cw = context.termGrid.cellWidth;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ui_core's node says the failure as it shows.
        ExcludeSemantics(
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(horizontal: cw),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textStyle.copyWith(color: theme.danger),
            ),
          ),
        ),
        // The keys reach it from the field, never by Tab.
        ExcludeFocus(
          child: RawButton(
            onPressed: error.retry,
            semanticLabel: retryText,
            excludeSemantics: true,
            builder: (context, states, _) => TermMenuRow(
              label: Text(retryText),
              states: {...states, if (error.focused) WidgetState.focused},
            ),
          ),
        ),
      ],
    );
  }
}
