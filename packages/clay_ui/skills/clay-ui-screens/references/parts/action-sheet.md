# Action sheet: `showClayActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`ClayMenu`](menu.md) on a desktop.
- [`showClayBottomSheet`](bottom-sheet.md) for details or a short task.
- [`ClayDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showClayActionSheet<T>(…)` gives `Future<T?>`: Shows a Clay action sheet: a slab floating up from the foot of the screen, or in the middle of a window `dialogFrom` wide, with its `title`, `message` and a key per action, and a second slab under it holding Cancel.

- `required BuildContext context`
- `required List<ClaySheetAction<T>> actions`: Lists the choices in reading order.
- `String? title`: Names the item or set of actions.
- `String? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel action.
- `double? dialogFrom = 600`

## Its pieces

`ClaySheetAction<T>(…)`

- `required Widget label`: Its text.
- `required T value`: What choosing it gives back.
- `Widget? icon`: Its glyph, before the text: an `Icon` or any widget.
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger text colour.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`ClayButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showClayActionSheet<bool>(
            context: context,
            title: 'File actions',
            actions: const [
              ClaySheetAction(label: Text('Pin'), value: true),
              ClaySheetAction(label: Text('Unpin'), value: false),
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
