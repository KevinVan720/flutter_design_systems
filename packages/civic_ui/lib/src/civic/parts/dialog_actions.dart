import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'button_stretch.dart';

/// The height of a field with its label at the user's text size.
double civicFieldRoom(BuildContext context) =>
    28 + 56 * MediaQuery.textScalerOf(context).scale(16) / 16;

/// The buttons of a dialog or a sheet, the most important first. On a phone, or
/// when they don't fit, they are one below the other.
class CivicDialogActions extends StatefulWidget {
  /// A row of [actions].
  const CivicDialogActions({super.key, required this.actions});

  /// The buttons, the most important first.
  final List<Widget> actions;

  @override
  State<CivicDialogActions> createState() => _CivicDialogActionsState();
}

class _CivicDialogActionsState extends State<CivicDialogActions> {
  bool _stacked = false;

  @override
  Widget build(BuildContext context) {
    // Keyed by their place in Civic's order, so each keeps its state (its
    // focus) as the bar turns them round.
    final actions = [
      for (final (i, action) in widget.actions.indexed)
        KeyedSubtree(key: ValueKey(i), child: action),
    ];
    if (MediaQuery.sizeOf(context).width < CivicLayout.medium) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CivicSpacing.s12,
        children: actions,
      );
    }
    // Stacked, every button spans the column (Civic's buttons keep their
    // words' width on a desk).
    return CivicButtonStretch(
      stretch: _stacked,
      child: RawActionBar(
        spacing: CivicSpacing.s16,
        overflowSpacing: CivicSpacing.s12,
        alignment: MainAxisAlignment.start,
        onStackedChanged: (stacked) {
          if (mounted && stacked != _stacked) {
            setState(() => _stacked = stacked);
          }
        },
        children: _stacked ? actions.reversed.toList() : actions,
      ),
    );
  }
}
