# Tooltip: `AntTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`AntPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`AntInput`](form-field.md) for help with filling in a field.

## How it is made

`AntTooltip(…)`

- `String? message`: The words; a screen reader says them too.
- `Widget? richMessage`: Other content, in place of the words.
- `AntPlacement placement = AntPlacement.top`: Where it stands; across the control where there is no room.
- `AntHue? hue`: Its colour; nearly black when null.
- `Duration wait = const Duration(milliseconds: 100)`: How long a pointer has to rest on the control.
- `required Widget child`: The control.

## Its pieces

`AntHue`: `red`, `volcano`, `orange`, `gold`, `yellow`, `lime`, `green`, `cyan`, `blue`, `geekblue`, `purple`, `magenta`

`AntPlacement`: `top`, `topStart`, `topEnd`, `bottom`, `bottomStart`, `bottomEnd`, `start`, `startTop`, `startBottom`, `end`, `endTop`, `endBottom`

Used with it: [`AntButton`](icon-button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => AntTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: AntButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
