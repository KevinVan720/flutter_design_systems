# Action sheet: `showStudioActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`StudioMenu`](menu.md) on a desktop.
- [`showStudioBottomSheet`](bottom-sheet.md) for details or a short task.
- [`StudioDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showStudioActionSheet<T>(…)` gives `Future<T?>`: Asks which of a few actions to take: a sheet up from the bottom with `title` (and `message`), the `actions` as a column of full-width keys, and a cancel key apart under them.

- `required BuildContext context`
- `required String title`: Names the item or set of actions.
- `required List<StudioSheetAction<T>> actions`: Lists the choices in reading order.
- `String? message`: Optional explanation above the choices.
- `String cancelLabel = 'Cancel'`: The label on the cancel action.
- `double? dialogFrom = 600`

## Its pieces

`StudioSheetAction<T>(…)`

- `required Widget label`: Its legend.
- `required T value`: What choosing it gives.
- `Widget? icon`: A glyph before its legend.
- `bool isDestructiveAction = false`: Whether it destroys something: its legend in red.

Used with it: [`StudioButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioButton(
        Text('File actions'),
        onPressed: () async {
          final choice = await showStudioActionSheet<bool>(
            context: context,
            title: 'File actions',
            actions: const [
              StudioSheetAction(label: Text('Pin'), value: true),
              StudioSheetAction(label: Text('Unpin'), value: false),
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
