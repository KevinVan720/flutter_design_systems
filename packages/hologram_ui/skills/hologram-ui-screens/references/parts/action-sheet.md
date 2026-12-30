# Action sheet: `showHologramActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`HologramMenu`](menu.md) on a desktop.
- [`showHologramBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showHologramDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showHologramActionSheet(…)` gives `Future<void>`: Opens a `HologramActionSheet` of `actions` from the foot of the window, and in the middle of one `dialogFrom` wide.

- `required BuildContext context`: Where it opens.
- `required List<HologramSheetAction> actions`: The choices: `HologramSheetAction`s, each with its words and a press; a loss marked `isDestructiveAction`.
- `Widget? title`: A line over the choices.
- `Widget? message`: Words under the title.
- `Widget? cancelLabel`: The cancel key's words; Cancel when null.
- `String? semanticLabel`
- `double? dialogFrom = 600`

## Its pieces

`HologramSheetAction(label, …)`

- `Widget label`: Its words.
- `required VoidCallback onPressed`: What it does.
- `bool isDestructiveAction = false`: Whether it destroys something: its words in the danger light.
- `Widget? icon`: A glyph before its words.
- `String? semanticLabel`: What a screen reader reads instead of the text.

Used with it: [`HologramButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramButton(
        onPressed: () => showHologramActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            HologramSheetAction(
              const Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            HologramSheetAction(
              const Text('Unpin'),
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
