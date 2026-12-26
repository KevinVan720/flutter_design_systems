/// What a list says while its search runs, and when it failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/feedback.dart';
import '../theme.dart';
import 'menu.dart';

/// A search's list while it looks: the spinner and the words, a cell in
/// from the frame as the words that nothing matches are.
class TermSearching extends StatelessWidget {
  /// The spinner and [text].
  const TermSearching({super.key, required this.text});

  /// The words.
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

/// A search's list when it failed: the words in the danger colour over a row
/// that runs it again, lit while the keys are on it (Down from the field).
class TermSearchFailed extends StatelessWidget {
  /// [text] over [retryText].
  const TermSearchFailed({
    super.key,
    required this.error,
    required this.text,
    required this.retryText,
  });

  /// What failed, and how to run it again.
  final RawSearchError error;

  /// The words for the failure.
  final String text;

  /// The row that runs it again.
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
