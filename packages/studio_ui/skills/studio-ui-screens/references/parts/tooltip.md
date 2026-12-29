# Tooltip: `StudioTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`StudioPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`StudioFormField`](form-field.md) for help with filling in a field.

## How it is made

`StudioTooltip(…)`

- `required String message`: Hint for the button in its current state.
- `required Widget child`: The control that owns the hint.
- `Widget? content`: What the tip shows in `message`'s place: a `Text` in the tip's lettering, or any widget (a shortcut's keys, a glyph beside text).

Used with it: [`StudioButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:studio_ui/studio_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => StudioTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: StudioButton(
      Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}
```
