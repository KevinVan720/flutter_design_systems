# Action sheet: `showOneActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`OneMenu`](menu.md) on a desktop.
- [`showOneBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showOneDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showOneActionSheet(…)` gives `Future<void>`: Shows an `OneActionSheet` of `actions` at a phone's foot, and in the middle of a window `dialogFrom` wide (null: at the foot there too).

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<OneSheetAction> actions`: The choices. Each `OneSheetAction` has a label and `onPressed`, and can have an icon or `isDestructiveAction`.
- `Widget? title`: A heading above the choices.
- `Widget? message`: A line of text under the heading.
- `Widget? cancelLabel`: The text of the Cancel button.
- `String? semanticLabel`
- `double? dialogFrom = 600`

## Its pieces

`OneSheetAction(label, …)`

- `String label`: Its words.
- `required VoidCallback? onPressed`: What it does, once the sheet has closed; null turns it off.
- `Widget? icon`: An icon before its words.
- `bool isDestructiveAction = false`: Whether it destroys something: its words are red.

Used with it: [`OneButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneButton(
        onPressed: () => showOneActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            OneSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            OneSheetAction(
              'Unpin',
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
