# Action sheet: `showNeumorphicActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`showNeumorphicMenu`](menu.md) on a desktop.
- [`NeumorphicBottomSheet`](bottom-sheet.md) for details or a short task.
- [`NeumorphicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showNeumorphicActionSheet<T>(context, …)` gives `Future<T?>`: Raises a `NeumorphicActionSheet` from the foot of the screen and returns the chosen action's value, or null when it is cancelled or dismissed.

- `BuildContext context`
- `required List<NeumorphicActionSheetAction<T>> actions`: Lists the choices in reading order.
- `String? title`: Names the item or set of actions.
- `String? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel action.
- `bool useRootNavigator = true`: Presents the sheet on the root navigator.

## Its pieces

`NeumorphicActionSheetAction<T>(value, …)`

- `T value`: What choosing it returns.
- `required Widget label`: Its text.
- `Widget? icon`: A glyph before its text.
- `bool destructive = false`: Whether it destroys something: a warning mark after its text, and it stands last before Cancel.
- `bool enabled = true`: Whether it can be chosen now.

Used with it: [`NeumorphicButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showNeumorphicActionSheet<bool>(
            context,
            title: 'File actions',
            actions: const [
              NeumorphicActionSheetAction(true, label: Text('Pin')),
              NeumorphicActionSheetAction(false, label: Text('Unpin')),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
