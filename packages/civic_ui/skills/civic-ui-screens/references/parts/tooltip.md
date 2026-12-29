# Tooltip: `CivicTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`CivicPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`CivicTextField`](form-field.md) for help with filling in a field.

## How it is made

`CivicTooltip(…)`

- `required String message`: What the tip says.
- `required Widget child`: What the tip belongs to.
- `RawPopoverSide side = RawPopoverSide.above`: Which side of it the tip opens on.
- `TooltipTriggerMode triggerMode = TooltipTriggerMode.longPress`: What opens the tip on a touch screen.
- `bool excludeFromSemantics = false`: Leaves the tip out for a screen reader, where the control already says it.

Used with it: [`CivicButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:civic_ui/civic_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicTooltip(
        message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
        child: CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => saved = !saved),
          child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
        ),
      ),
      Text(saved ? 'In Saved files' : 'Not saved'),
    ],
  );
}
```
