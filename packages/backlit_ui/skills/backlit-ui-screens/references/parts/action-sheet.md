# Action sheet: `showBacklitActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`BacklitMenu`](menu.md) on a desktop.
- [`showBacklitBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showBacklitDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showBacklitActionSheet(…)` gives `Future<void>`: Shows a `BacklitActionSheet` of `actions` at the window's foot, and in the middle of one `dialogFrom` wide.

- `required BuildContext context`: A context under the app's navigator.
- `required List<BacklitSheetAction> actions`: The choices: each a `BacklitSheetAction` with a label, `onPressed`, an optional icon and `isDestructiveAction`.
- `Widget? title`: A heading over the choices.
- `Widget? message`: A line under the heading.
- `Widget? cancelLabel`: The words on the separate Cancel button.
- `String? semanticLabel`: Names the sheet for a screen reader when it has no title.
- `double? dialogFrom = 600`

## Its pieces

`BacklitSheetAction(label, …)`

- `String label`: Its words.
- `required VoidCallback? onPressed`: What it does, once the sheet has closed; null turns it off.
- `Widget? icon`: An icon before its words.
- `bool isDestructiveAction = false`: Whether it destroys something: its words are red.

Used with it: [`BacklitButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitButton(
        onPressed: () => showBacklitActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            BacklitSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            BacklitSheetAction(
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
