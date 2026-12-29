# Action sheet: `LedgerActionSheet.show`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`LedgerMenu`](menu.md) on a desktop.
- [`LedgerSheet.show`](bottom-sheet.md) for details or a short task.
- [`LedgerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`LedgerActionSheet.show<T>(context, …)` gives `Future<T?>`: Raises `actions` on a sheet titled `title` (on a phone off the bottom edge, at desktop width as a dialog) with Cancel at its foot.

- `BuildContext context`
- `required String title`: Names the item or set of actions.
- `required List<LedgerSheetAction<T>> actions`: Lists the choices in reading order.
- `String? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel action.

## Its pieces

`LedgerSheetAction<T>(label, …)`

- `String label`: Its text.
- `required T value`: What choosing it answers.
- `Widget? icon`: A glyph before its text.
- `bool isDestructiveAction = false`: Whether it cannot be taken back: set in the vermilion.

Used with it: [`LedgerButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerButton(
        Text('File actions'),
        onPressed: () async {
          final choice = await LedgerActionSheet.show<bool>(
            context,
            title: 'File actions',
            actions: const [
              LedgerSheetAction('Pin', value: true),
              LedgerSheetAction('Unpin', value: false),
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
