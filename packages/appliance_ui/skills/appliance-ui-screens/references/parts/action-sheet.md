# Action sheet: `showApplianceActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`ApplianceMenu`](menu.md) on a desktop.
- [`showApplianceBottomSheet`](bottom-sheet.md) for details or a short task.
- [`ApplianceDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showApplianceActionSheet(…)` gives `Future<void>`: Raises an `ApplianceActionSheet` of `actions` from the screen's foot, or in the middle of a window `dialogFrom` wide; a choice closes it and then runs.

- `required BuildContext context`
- `required List<ApplianceSheetAction> actions`: Lists the choices in reading order.
- `Widget? title`: Names the item or set of actions.
- `Widget? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel action.
- `double? dialogFrom = 600`

## Its pieces

`ApplianceSheetAction(label, …)`

- `Widget label`: Its text: a `Text` in a menu row's print (said to a screen reader), or any widget as given.
- `required VoidCallback onPressed`: Runs it (`showApplianceActionSheet` closes the sheet first).
- `bool isDestructiveAction = false`: Whether it destroys something: printed in the danger colour.

Used with it: [`ApplianceButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});
  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ApplianceButton(
        child: Text('File actions'),
        onPressed: () => showApplianceActionSheet(
          context: context,
          title: Text('File actions'),
          actions: [
            ApplianceSheetAction(
              Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            ApplianceSheetAction(
              Text('Unpin'),
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
