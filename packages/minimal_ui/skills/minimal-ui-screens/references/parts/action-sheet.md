# Action sheet: `showMinimalActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`MinimalMenu`](menu.md) on a desktop.
- [`showMinimalBottomSheet`](bottom-sheet.md) for details or a short task.
- [`MinimalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showMinimalActionSheet(context, …)` gives `Future<void>`: Raises a `MinimalActionSheet` over the app from the bottom, on a dimmed page, with a Cancel row.

- `BuildContext context`
- `required List<MinimalActionSheetAction> actions`: Lists the choices in reading order.
- `Widget? title`: Names the item or set of actions.
- `Widget? message`: Optional explanation above the choices.
- `double? dialogFrom = 600`

## Its pieces

`MinimalActionSheetAction(label, …)`

- `Widget label`: What the action says.
- `Widget? icon`: A glyph before the label.
- `VoidCallback? onPressed`: Null greys the action.
- `bool destructive = false`: The action deletes or discards: its text takes the destructive colour.

Used with it: [`MinimalButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButton(
        child: Text('File actions'),
        onPressed: () => showMinimalActionSheet(
          context,
          title: Text('File actions'),
          actions: [
            MinimalActionSheetAction(
              Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            MinimalActionSheetAction(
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
