# Action sheet: `showPolariscopeActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`PolariscopeMenu`](menu.md) on a desktop.
- [`showPolariscopeBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showPolariscopeDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showPolariscopeActionSheet(…)` gives `Future<void>`: Shows a `PolariscopeActionSheet` of `actions` at the screen's foot, and in the middle of a window `dialogFrom` wide; the chosen action runs once the sheet has closed.

- `required BuildContext context`: A context under the app's navigator.
- `required List<PolariscopeSheetAction> actions`: The choices: each a `PolariscopeSheetAction` with a label, `onPressed`, an optional icon and `isDestructiveAction`.
- `Widget? title`: A heading over the choices.
- `Widget? message`: A line under the heading.
- `Widget? cancelLabel`: The words on the separate Cancel plate.
- `String? semanticLabel`
- `double? dialogFrom = 600`

## Its pieces

`PolariscopeSheetAction(label, …)`

- `String label`: Its words.
- `required VoidCallback onPressed`: What it does, once the sheet has closed.
- `Widget? icon`: An icon before the words.
- `bool isDestructiveAction = false`: Whether it destroys something: its words in the danger ink.

Used with it: [`PolariscopeButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButton(
        onPressed: () => showPolariscopeActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            PolariscopeSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            PolariscopeSheetAction(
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
