# Action sheet: `showComicActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`ComicMenuAnchor`](menu.md) on a desktop.
- [`ComicBottomSheet`](bottom-sheet.md) for details or a short task.
- [`ComicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showComicActionSheet<T>(context, …)` gives `Future<T?>`: Raises a `ComicActionSheet` and returns the chosen value, or null on cancel or dismissal.

- `BuildContext context`
- `required List<ComicSheetAction<T>> actions`: Lists the choices in reading order.
- `Widget? title`: Names the item or set of actions.
- `Widget? message`: Optional explanation above the choices.
- `String? cancelLabel`: The label on the cancel action.
- `double? dialogFrom = 600`

## Its pieces

`ComicSheetAction<T>(label, …)`

- `String label`: Its text.
- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `required T value`: What `showComicActionSheet` returns for it.
- `Widget? icon`: An optional glyph before the text.
- `bool isDestructiveAction = false`: Destroys something: the danger tone.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`ComicButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showComicActionSheet<bool>(
            context,
            title: Text('File actions'),
            actions: const [
              ComicSheetAction('Pin', value: true),
              ComicSheetAction('Unpin', value: false),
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
