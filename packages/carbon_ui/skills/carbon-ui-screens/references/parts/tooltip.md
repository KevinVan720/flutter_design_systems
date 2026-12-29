# Tooltip: `CarbonTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`CarbonPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`CarbonTextField`](form-field.md) for help with filling in a field.

## How it is made

`CarbonTooltip(…)`

- `required String message`: What it says: what a screen reader hears, and what the note shows unless `content` is given.
- `required Widget child`: What it is the tooltip of.
- `Widget? content`: What the note shows instead of `message` (a `Text` takes the small body text style): rich text, or a label with a keyboard shortcut beside it.

Used with it: [`CarbonButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => CarbonTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: CarbonButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
