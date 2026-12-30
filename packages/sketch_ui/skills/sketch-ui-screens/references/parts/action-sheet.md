# Action sheet: `showSketchActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`SketchMenu`](menu.md) on a desktop.
- [`showSketchBottomSheet`](bottom-sheet.md) for details or a short task.
- [`SketchDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showSketchActionSheet<T>(…)` gives `Future<T?>`: Shows a sheet with a button for each of `actions` and one to cancel, and completes with the value of the chosen action, or null.

- `required BuildContext context`: The context the sheet opens over.
- `required List<SketchSheetAction<T>> actions`: Lists the choices in reading order.
- `Widget? title`: Names the item or set of actions.
- `Widget? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel action.
- `double? dialogFrom = 600`

## Its pieces

`SketchSheetAction<T>(…)`

- `required String label`: Its text.
- `required T value`: The value that `showSketchActionSheet` completes with when it is chosen.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it destroys something.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`SketchButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchButton(
        onPressed: () async {
          final choice = await showSketchActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              SketchSheetAction(label: 'Pin', value: true),
              SketchSheetAction(label: 'Unpin', value: false),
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
