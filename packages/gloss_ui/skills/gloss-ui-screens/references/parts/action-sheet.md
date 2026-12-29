# Action sheet: `showGlossActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`GlossMenu`](menu.md) on a desktop.
- [`showGlossSheet`](bottom-sheet.md) for details or a short task.
- [`GlossDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showGlossActionSheet<T>(…)` gives `Future<T?>`: Shows an action sheet: a few things to do with what was pressed, as pearl keys stacked on a porcelain panel rising from the foot, or in the middle of a window `dialogFrom` wide, a cancel key apart under them.

- `required BuildContext context`
- `required List<GlossSheetAction<T>> actions`: Lists the choices in reading order.
- `Widget? title`: Names the item or set of actions.
- `Widget? message`: Optional explanation above the choices.
- `Widget? cancelLabel`: The label on the cancel action.
- `double? dialogFrom = 600`

## Its pieces

`GlossSheetAction<T>(…)`

- `required Widget label`: Its text.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `required T value`: What the sheet closes with when it is pressed.
- `Widget? icon`: Its glyph: an `Icon` (sized and coloured by the key), an SVG, a painted mark.
- `bool isDestructiveAction = false`: Whether it destroys something: danger text colour.
- `bool enabled = true`: Whether it can be pressed.

Used with it: [`GlossButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showGlossActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              GlossSheetAction(label: Text('Pin'), value: true),
              GlossSheetAction(label: Text('Unpin'), value: false),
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
