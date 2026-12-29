# Action sheet: `showFluent2ActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`Fluent2Menu`](menu.md) on a desktop.
- [`Fluent2BottomSheet`](bottom-sheet.md) for details or a short task.
- [`Fluent2Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`showFluent2ActionSheet<T>(context, …)` gives `Future<T?>`: Raises a `Fluent2ActionSheet` of `actions` off the bottom edge, or in the middle of a window `dialogFrom` wide (null: off the bottom edge there too); answers the chosen value, or null on the way out, Escape or the overlay.

- `BuildContext context`
- `required List<Fluent2ActionSheetAction<T>> actions`: Lists the choices in reading order.
- `String? title`: Names the item or set of actions.
- `String? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel action.
- `double? dialogFrom = 600`

## Its pieces

`Fluent2ActionSheetAction<T>(value, label, …)`

- `T value`: What choosing it answers.
- `String label`: Its text.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `Widget? icon`: The glyph before the text.
- `bool destructive = false`: A loss: its text takes the danger text colour.
- `bool enabled = true`: False: it can't be chosen.

Used with it: [`Fluent2Button`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2Button(
        onPressed: () async {
          final choice = await showFluent2ActionSheet<bool>(
            context,
            title: 'File actions',
            actions: const [
              Fluent2ActionSheetAction(true, 'Pin'),
              Fluent2ActionSheetAction(false, 'Unpin'),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
        child: Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
