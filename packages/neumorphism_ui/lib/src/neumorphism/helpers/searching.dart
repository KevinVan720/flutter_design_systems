// What a list of options says while its search runs, and when it failed: a combobox's, a multi-select's and the
// mentions' list.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';
import '../tell.dart' show NeumorphicCircularProgressIndicator;
import '../theme.dart';
import 'panel.dart';

/// The row that shows that a search is running, with [inset] at its sides.
Widget neumorphicSearching(BuildContext context, {double inset = 12}) =>
    Padding(
      padding: EdgeInsets.symmetric(horizontal: inset, vertical: 10),
      child: Row(
        children: [
          const ExcludeSemantics(
            child: NeumorphicCircularProgressIndicator(size: 18),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              NeumorphicLocalizations.of(context).loading,
              style: NeumorphicTheme.of(context).textTheme.caption,
            ),
          ),
        ],
      ),
    );

/// The row that shows that a search has failed, in a list with the spaces [list].
Widget neumorphicSearchFailed(
  RawSearchError failure, {
  required ({double panel, double row}) list,
}) => _SearchFailed(failure: failure, list: list);

// A search that failed, in the list's panel: what happened, and Try again as the list's one row. The keys light it from
// the field (ui_core's RawSearchError.focused) and it never takes the focus itself, as an option row does not; the
// pointer raises it and a press runs the search again.
class _SearchFailed extends StatefulWidget {
  const _SearchFailed({required this.failure, required this.list});

  /// The error of the search.
  final RawSearchError failure;

  /// The spaces of the list and of its rows.
  final ({double panel, double row}) list;

  @override
  State<_SearchFailed> createState() => _SearchFailedState();
}

class _SearchFailedState extends State<_SearchFailed> {
  final _unfocusable = FocusNode(
    debugLabel: 'Try again',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _unfocusable.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final label = NeumorphicLocalizations.of(context).tryAgain;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.list.row,
            vertical: 10,
          ),
          child: Text(
            RawWidgetsLocalizations.of(context).searchFailedMessage,
            style: t.textTheme.caption,
          ),
        ),
        RawButton(
          onPressed: widget.failure.retry,
          focusNode: _unfocusable,
          semanticLabel: label,
          builder: (context, states, _) => NeumorphicPanelRow(
            label: Text(label),
            states: {
              ...states,
              if (widget.failure.focused) WidgetState.focused,
            },
            inset: widget.list.row,
            panelInset: widget.list.panel,
          ),
        ),
      ],
    );
  }
}
