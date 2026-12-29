# Action sheet: `showStreamlineActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`StreamlineMenu`](menu.md) on a desktop.
- [`showStreamlineBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showStreamlineDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showStreamlineActionSheet(…)` gives `Future<void>`: Shows a `StreamlineActionSheet` of `actions`, risen from the foot, or in the middle of a window `dialogFrom` wide; runs the one chosen once the sheet has shut.

- `required BuildContext context`: A context under the app's navigator.
- `required List<StreamlineSheetAction> actions`: The choices: each a `StreamlineSheetAction` with a label, `onPressed`, an optional icon and `isDestructiveAction`.
- `Widget? title`: A heading over the choices.
- `Widget? message`: A line under the heading.
- `Widget? cancelLabel`: The words on the separate Cancel plate.
- `String? semanticLabel`
- `double? dialogFrom = 600`

## Its pieces

`StreamlineSheetAction(label, …)`

- `String label`: Its name.
- `required VoidCallback onPressed`: What it does.
- `Widget? icon`: An icon before the name.
- `bool isDestructiveAction = false`: Whether it destroys something: it becomes the stop key, last.

Used with it: [`StreamlineButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButton(
        onPressed: () => showStreamlineActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            StreamlineSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            StreamlineSheetAction(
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
