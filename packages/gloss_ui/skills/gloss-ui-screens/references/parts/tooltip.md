# Tooltip: `GlossTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`GlossPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`GlossFormField`](form-field.md) for help with filling in a field.

## How it is made

`GlossTooltip(…)`

- `String? message`: Hint for the button in its current state.
- `InlineSpan? richMessage`: Styled tooltip content with a plain-text accessibility equivalent.
- `required Widget child`: The control that owns the hint.

Used with it: [`GlossButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => GlossTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: GlossButton(
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}
```
