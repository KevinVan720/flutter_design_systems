# Action sheet: `showCyberdeckActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`CyberdeckMenu`](menu.md) on a desktop.
- [`showCyberdeckBottomSheet`](bottom-sheet.md) for details or a short task.
- [`CyberdeckDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCyberdeckActionSheet(…)` gives `Future<void>`: Shows a `CyberdeckActionSheet` standing on the shell's navigation bar only on phones (covering any page footer below it) or as a centered dialog on desks.

- `required BuildContext context`: The context the sheet opens over.
- `Widget? title`: Names the item or set of actions.
- `String? semanticLabel`
- `required List<CyberdeckActionSheetItem> actions`: The choices in reading order: `CyberdeckActionSheetItem`s, a loss marked `isDestructive`.

## Its pieces

`CyberdeckActionSheetItem(…)`

- `required Widget label`: What it does: a `Text` is set in the button's lettering; any other widget is laid out as given.
- `required VoidCallback onPressed`: Callback invoked when selected.
- `Widget? icon`: A leading icon, any widget, sized and coloured by the row's `IconTheme`.
- `bool isDestructiveAction = false`: Whether the action confirms a destructive change.

Used with it: [`CyberdeckButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckButton(
        onPressed: () => showCyberdeckActionSheet(
          context: context,
          title: Text('File actions'),
          actions: [
            CyberdeckActionSheetItem(
              label: Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            CyberdeckActionSheetItem(
              label: Text('Unpin'),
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
