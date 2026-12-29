# Tooltip: `Fluent2Tooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`Fluent2Popover`](popover.md) for a note that has to be read, or that holds a control.
- [`Fluent2FormField`](form-field.md) for help with filling in a field.

## How it is made

`Fluent2Tooltip(…)`

- `required String message`: Hint for the button in its current state.
- `required Widget child`: The control that owns the hint.
- `Fluent2TooltipAppearance appearance = Fluent2TooltipAppearance.normal`: Fluent's `appearance`: normal or inverted.
- `Fluent2TooltipPosition position = Fluent2TooltipPosition.above`: Preferred position relative to the control.
- `bool withArrow = false`: Draws the pointer toward the control.
- `bool excludeFromSemantics = false`: Whether a screen reader leaves `message` out, as Material's `Tooltip.excludeFromSemantics` does: for words the control already says.

## Its pieces

`Fluent2TooltipAppearance`: `normal`, `inverted`

`Fluent2TooltipPosition`: `above`, `below`, `after`

Used with it: [`Fluent2Button`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Fluent2Tooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: Fluent2Button(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
