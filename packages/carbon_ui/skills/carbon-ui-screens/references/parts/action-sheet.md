# Action sheet: `showCarbonActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`CarbonMenu`](menu.md) on a desktop.
- [`showCarbonBottomSheet`](bottom-sheet.md) for details or a short task.
- [`CarbonDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCarbonActionSheet<T>(…)` gives `Future<T?>`: Shows a few actions to choose from at the bottom of the screen, with a "Cancel" button.

- `required BuildContext context`: The context the sheet opens over.
- `required List<CarbonSheetAction<T>> actions`: The choices, in reading order: each a `CarbonSheetAction` with its label, value and icon, a destructive one in the error colour.
- `Widget? title`: Names the item or set of actions.
- `Widget? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel key under the rule; the locale’s Cancel by default.
- `double? dialogFrom = 600`

## Its pieces

`CarbonSheetAction<T>(…)`

- `required String label`: Its label.
- `required T value`: What `showCarbonActionSheet` returns when it is chosen.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`CarbonButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonButton(
        onPressed: () async {
          final choice = await showCarbonActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              CarbonSheetAction(label: 'Pin', value: true),
              CarbonSheetAction(label: 'Unpin', value: false),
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
