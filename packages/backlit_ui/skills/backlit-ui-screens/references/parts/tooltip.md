# Tooltip: `BacklitTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`BacklitPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`BacklitTextField`](form-field.md) for help with filling in a field.

## How it is made

`BacklitTooltip(…)`

- `String? message`: The tip's words.
- `Widget? richMessage`: A tip with styled content, in place of `message`.
- `required Widget child`: What the tip explains: on hover, focus or a long press.

Used with it: [`BacklitButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => BacklitTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: BacklitButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
