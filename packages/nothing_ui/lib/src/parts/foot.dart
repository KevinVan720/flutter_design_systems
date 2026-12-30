import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';

/// Whether [actions] are below each other.
bool nothingStacks(List<Widget> actions) =>
    actions.any((action) => action is NothingButton && action.expand);

/// The buttons at the bottom of a dialog or a sheet; null for none. They are
/// below each other if they don't fit or are [NothingButton.expand].
Widget? nothingFoot(List<Widget> actions, {double gap = 22}) {
  if (actions.isEmpty) return null;
  final stacked = nothingStacks(actions);
  return Padding(
    padding: EdgeInsets.only(top: gap),
    child: stacked
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, action) in actions.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  action,
                ],
              ],
            ),
          )
        : RawActionBar(children: actions),
  );
}
