# Action sheet: `showKeycapActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`KeycapMenu`](menu.md) on a desktop.
- [`showKeycapBottomSheet`](bottom-sheet.md) for details or a short task.
- [`KeycapDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showKeycapActionSheet(…)` gives `Future<void>`: Slides a `KeycapActionSheet` up from the keyboard's front edge, or sets it in the middle of a window `dialogFrom` wide; an action closes it before it runs.

- `required BuildContext context`
- `required List<KeycapSheetAction> actions`: Lists the choices in reading order.
- `Widget? title`: Names the item or set of actions.
- `Widget? message`: Optional explanation above the choices.
- `Widget? cancelLabel`: The label on the cancel action.
- `String? semanticLabel`
- `double? dialogFrom = 600`

## Its pieces

`KeycapSheetAction(label, …)`

- `Widget label`: Its text.
- `required VoidCallback onPressed`: What it does; the sheet closes first.
- `bool isDestructiveAction = false`: Whether it destroys something (printed in the danger text colour).
- `Widget? icon`: A glyph before the text.
- `String? semanticLabel`: What a screen reader calls it: `label`'s text when it is a `Text`.

Used with it: [`KeycapButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapButton(
        onPressed: () => showKeycapActionSheet(
          context: context,
          title: Text('File actions'),
          actions: [
            KeycapSheetAction(
              Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            KeycapSheetAction(
              Text('Unpin'),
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
