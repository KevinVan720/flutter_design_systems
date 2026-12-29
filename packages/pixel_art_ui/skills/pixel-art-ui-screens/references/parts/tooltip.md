# Tooltip: `PixelTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`PixelPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`PixelTextField`](form-field.md) for help with filling in a field.

## How it is made

`PixelTooltip(…)`

- `String? message`: Its text; a screen reader hears it with what it names.
- `Widget? richMessage`: What the plate shows instead of `message`: a `Text.rich`, say.
- `required Widget child`: What it names.

Used with it: [`PixelButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => PixelTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: PixelButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
