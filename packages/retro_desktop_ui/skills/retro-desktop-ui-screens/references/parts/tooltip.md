# Tooltip: `RetroDesktopTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`RetroDesktopPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`RetroDesktopFormField`](form-field.md) for help with filling in a field.

## How it is made

`RetroDesktopTooltip(…)`

- `required String message`: Hint for the button in its current state.
- `Widget? content`: The tip as a widget, drawn on the tip's surface in `message`'s place; `message` stays what a screen reader reads.
- `required Widget child`: The control that owns the hint.
- `Duration waitDuration = const Duration(milliseconds: 400)`: Delay before the hint appears on hover.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopTooltip(
      message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
      child: RetroDesktopButton(
        Text(saved ? 'Remove bookmark' : 'Bookmark'),
        onPressed: () => setState(() => saved = !saved),
      ),
    ),
  );
}
```
