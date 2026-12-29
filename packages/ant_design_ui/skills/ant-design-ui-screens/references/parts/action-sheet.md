# Action sheet: `showAntActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`AntDropdown`](menu.md) on a desktop.
- [`showAntPopup`](bottom-sheet.md) for details or a short task.
- [`showAntModal`](dialog.md) for a question that has to be answered.

## How it is made

`showAntActionSheet(…)` gives `Future<void>`: Shows an `AntActionSheet` of `actions` at a phone's foot, and in the middle of a window `dialogFrom` wide (null: at the foot there too).

- `required BuildContext context`: The context of the page it opens over.
- `required List<AntAction> actions`: What it offers, each an `AntAction`.
- `Widget? extra`: A quiet line over the actions.
- `Widget? cancelLabel`: The words of the row that closes it.
- `String? semanticLabel`: Its name for a screen reader.
- `double? dialogFrom = 600`

## Its pieces

`AntAction(label, …)`

- `String label`: Its words.
- `required VoidCallback? onPressed`: What it does, once the sheet has closed; null turns it off.
- `String? description`: A line under its words.
- `bool danger = false`: Whether it destroys something: its words are red.
- `bool chosen = false`: Whether it is what holds now: its words are strong.

Used with it: [`AntButton`](icon-button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton(
        onPressed: () => showAntActionSheet(
          context: context,
          extra: const Text('File actions'),
          actions: [
            AntAction('Pin', onPressed: () => setState(() => pinned = true)),
            AntAction('Unpin', onPressed: () => setState(() => pinned = false)),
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
