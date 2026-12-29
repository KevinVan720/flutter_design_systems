# Action sheet: `showPixelActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`PixelMenu`](menu.md) on a desktop.
- [`showPixelBottomSheet`](bottom-sheet.md) for details or a short task.
- [`PixelDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showPixelActionSheet(…)` gives `Future<void>`: Shows a `PixelActionSheet` of `actions` at the screen's foot, and in the middle of a window `dialogFrom` wide, over a dithered scrim.

- `required BuildContext context`
- `required List<PixelSheetAction> actions`: Lists the choices in reading order: each a `PixelSheetAction` with its label, a glyph if it has one, and the danger colour for one that destroys.
- `Widget? title`: Names the item or set of actions.
- `Widget? message`: Optional explanation above the choices.
- `Widget? cancelLabel`: The words on the Cancel key under the window; the locale's Cancel by default.
- `String? semanticLabel`
- `double? dialogFrom = 600`

## Its pieces

`PixelSheetAction(label, …)`

- `Widget label`: What it says: usually a `Text`.
- `required VoidCallback onPressed`: What it does; the sheet closes first.
- `bool isDestructiveAction = false`: Whether it destroys something: its words take the danger colour.
- `Widget? icon`: A glyph before its label.
- `String? semanticLabel`: What a screen reader calls it, when `label` is not text.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelButton(
        onPressed: () => showPixelActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            PixelSheetAction(
              const Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            PixelSheetAction(
              const Text('Unpin'),
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
        child: const Text('File actions'),
      ),
      const PixelGapY(6),
      PixelText(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
