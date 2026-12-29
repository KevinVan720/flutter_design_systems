# Tooltip: `AuroraTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`AuroraPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`AuroraTextField`](form-field.md) for help with filling in a field.

## How it is made

`AuroraTooltip(…)`

- `String? message`: The text of the tooltip.
- `Widget? richMessage`: Text with styles of its own, instead of `message`.
- `required Widget child`: The widget to explain. The tooltip shows when you point at it, give it the focus or press and hold it.

Used with it: [`AuroraButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => AuroraTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: AuroraButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
