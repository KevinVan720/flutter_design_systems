# Action sheet: `showWeActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`WeMenu`](menu.md) on a desktop.
- [`showWeBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showWeDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showWeActionSheet(…)` gives `Future<void>`: Shows a `WeActionSheet` of `actions` at the window's foot, and in a wide window a menu where the reader pressed.

- `required BuildContext context`: A context under the app's navigator.
- `required List<WeSheetAction> actions`: The choices: each a `WeSheetAction` with a label, `onPressed`, an optional icon and `isDestructiveAction`.
- `Widget? title`: A heading over the choices.
- `Widget? message`: A line under the heading.
- `Widget? cancelLabel`: The words on the separate Cancel button.
- `String? semanticLabel`: Names the sheet for a screen reader when it has no title.

Used with it: [`WeButton`](button.md), [`WeSheetAction`](over-the-page.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeButton(
        onPressed: () => showWeActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            WeSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            WeSheetAction(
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
