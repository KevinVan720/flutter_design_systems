# Tooltip: `WeTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`WePopover`](popover.md) for a note that has to be read, or that holds a control.
- [`WeTextField`](form-field.md) for help with filling in a field.

## How it is made

`WeTooltip(…)`

- `String? message`: The words; a screen reader reads them too.
- `Widget? richMessage`: What is shown in place of `message`: words in several styles, a key.
- `WeSide side = WeSide.below`: Where it stands: under its `child`, or beside it for a button in a bar at the side, whose next button it would cover.
- `required Widget child`: What it is about.

Used with it: [`WeButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => WeTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: WeButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
