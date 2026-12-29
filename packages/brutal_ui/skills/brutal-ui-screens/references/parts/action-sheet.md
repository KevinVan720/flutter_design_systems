# Action sheet: `showBrutalActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`BrutalMenu`](menu.md) on a desktop.
- [`showBrutalSheet`](bottom-sheet.md) for details or a short task.
- [`BrutalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showBrutalActionSheet<T>(…)` gives `Future<T?>`: Asks for one of `actions` from a sheet at the foot of a phone's screen, and in the middle of a window `dialogFrom` wide: `message` over the choices, stacked on rules in one box, and a cancel button under them (`cancelLabel`; null says the reader's word, `RawWidgetsLocalizations.cancelButtonLabel`).

- `required BuildContext context`
- `required String title`: Names the item or set of actions.
- `required List<BrutalSheetAction<T>> actions`: Lists the choices in reading order.
- `String? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel action.
- `double? dialogFrom = 600`

## Its pieces

`BrutalSheetAction<T>(…)`

- `required Widget label`: What it says.
- `required T value`: What the sheet answers when it is chosen.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it destroys: drawn in the danger colour.

Used with it: [`BrutalButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showBrutalActionSheet<bool>(
            context: context,
            title: 'File actions',
            actions: const [
              BrutalSheetAction(label: Text('Pin'), value: true),
              BrutalSheetAction(label: Text('Unpin'), value: false),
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
