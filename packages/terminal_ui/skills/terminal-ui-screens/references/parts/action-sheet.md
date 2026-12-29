# Action sheet: `showTermActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`TermMenu`](menu.md) on a desktop.
- [`TermSheet`](bottom-sheet.md) for details or a short task.
- [`TermDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showTermActionSheet<T>(…)` gives `Future<T?>`: A list of actions at the screen's foot, and in the middle of a window `dialogFrom` wide: `title` cut into the top line, `message` dim under it, a row per action (lit under the keyboard or a pointer, the destructive in red) and `cancel` last.

- `required BuildContext context`
- `required List<TermSheetAction<T>> actions`: Commands with typed return values.
- `Widget? title`: Heading above the commands.
- `Widget? message`
- `String? cancelLabel`: The label on the dismissal action.
- `double? dialogFrom = 600`

## Its pieces

`TermSheetAction<T>(…)`

- `required Widget label`: Its text.
- `required T value`: What the sheet completes with.
- `bool isDestructiveAction = false`: Whether it destroys something: in the danger colour.

Used with it: [`TermButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermButton(
        label: Text('File actions'),
        onPressed: () async {
          final choice = await showTermActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              TermSheetAction(label: Text('Pin'), value: true),
              TermSheetAction(label: Text('Unpin'), value: false),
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
