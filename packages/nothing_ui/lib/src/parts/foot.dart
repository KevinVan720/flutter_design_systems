import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';

/// Whether [actions] stand under each other. Not exported.
bool nothingStacks(List<Widget> actions) =>
    actions.any((action) => action is NothingButton && action.expand);

/// The buttons at the foot of a dialog or a sheet: at the end of a line, or
/// under each other when they have no room or are [NothingButton.expand]. Null
/// when there are none. Not exported.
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
