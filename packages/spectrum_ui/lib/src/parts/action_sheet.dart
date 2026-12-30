import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/style.dart';
import 'common.dart';
import 'menu.dart';
import 'sheet.dart';

/// A row of [showSpectrumActionSheet].
///
/// {@category Overlays}
@immutable
class SpectrumSheetAction {
  /// An action with [label].
  const SpectrumSheetAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.description,
    this.isDestructiveAction = false,
  });

  /// The label.
  final String label;

  /// Called when pressed, after the sheet has closed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// A second line below the label.
  final String? description;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;
}

/// Opens a sheet at the bottom of the screen with [actions] for one thing. In a
/// window of [dialogFrom] or wider it is a dialog in the middle; null keeps it
/// at the bottom.
///
/// On a desktop, a [SpectrumMenu] at the button is better.
///
/// ```dart
/// await showSpectrumActionSheet(
///   context: context,
///   title: const Text('Harbour film'),
///   actions: [
///     SpectrumSheetAction('Rename', onPressed: rename),
///     SpectrumSheetAction(
///       'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showSpectrumActionSheet({
  required BuildContext context,
  required List<SpectrumSheetAction> actions,
  Widget? title,
  Widget? message,
  String? semanticLabel,
  double? dialogFrom = 600,
  SpectrumStyle? style,
}) async {
  final chosen = await showSpectrumBottomSheet<SpectrumSheetAction>(
    context: context,
    title: title,
    semanticLabel: semanticLabel,
    dialogFrom: dialogFrom,
    style: style,
    maxWidth: 480,
    builder: (context) {
      final part = SpectrumPart(context, const [], const {});
      final icons = actions.any((action) => action.icon != null);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message case final words?)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DefaultTextStyle(
                style: part.type.body.s.copyWith(color: part.colors.subdued),
                textAlign: TextAlign.center,
                child: words,
              ),
            ),
          for (final action in actions)
            RawButton(
              onPressed: action.onPressed == null
                  ? null
                  : () => Navigator.of(context).pop(action),
              builder: (context, states, _) => SpectrumPressable(
                child: SpectrumMenuRow(
                  label: Text(action.label),
                  description: action.description,
                  leading: action.icon,
                  isDestructiveAction: action.isDestructiveAction,
                  states: states,
                  columns: SpectrumMenuColumns(icons: icons),
                  size: SpectrumSize.l,
                ),
              ),
            ),
        ],
      );
    },
  );
  chosen?.onPressed?.call();
}
