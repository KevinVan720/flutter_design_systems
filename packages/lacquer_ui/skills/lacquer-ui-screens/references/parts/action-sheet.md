# Action sheet: `showLacquerActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`LacquerMenu`](menu.md) on a desktop.
- [`showLacquerBottomSheet`](bottom-sheet.md) for details or a short task.
- [`LacquerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showLacquerActionSheet<T>(…)` gives `Future<T?>`: Shows a Lacquer action sheet: a sheet rising from the screen's foot with its `title` in tracked capitals, its `message`, a button for each action and Cancel under a hairline.

- `required BuildContext context`: The context the sheet opens over.
- `required List<LacquerSheetAction<T>> actions`: Lists the choices in reading order.
- `Widget? title`: Names the item or set of actions.
- `Widget? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel action.
- `double? dialogFrom = 600`

## Its pieces

`LacquerSheetAction<T>(…)`

- `required Widget label`: Its text.
- `required T value`: What choosing it gives back.
- `Widget? icon`: Its glyph, before the text.
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger red.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`LacquerButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerButton(
        onPressed: () async {
          final choice = await showLacquerActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              LacquerSheetAction(label: Text('Pin'), value: true),
              LacquerSheetAction(label: Text('Unpin'), value: false),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
