import 'package:flutter/widgets.dart';

import 'button.dart';

/// Whether [actions] stand under each other. Not exported.
bool nothingStacks(List<Widget> actions) =>
    actions.any((action) => action is NothingButton && action.wide);

/// The buttons at the foot of a dialog or a sheet: a pair at the end of a
/// line, or, when they are [NothingButton.wide], under each other. Null when
/// there are none. Not exported.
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
        : Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: actions,
          ),
  );
}
