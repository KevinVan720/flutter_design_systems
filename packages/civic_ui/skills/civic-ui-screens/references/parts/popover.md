# Popover: `CivicPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`CivicTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`CivicMenu`](menu.md) for a list of commands.
- [`CivicDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`CivicPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds what opens the popover, given its anchor.
- `required Widget content`: What the popover says.
- `Widget? title`: Names the popover, as its heading.
- `String? semanticLabel`: Names it for a screen reader where there is no title.
- `double width = 320`: Its width where there is room.
- `MenuController? controller`: Opens and closes the panel; null creates one.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.
- `RawPopoverSide side = RawPopoverSide.below`: Which side of the anchor it opens on.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which side of the button it is aligned with.

Used with it: [`CivicButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CivicPopover(
    title: Text('Sharing details'),
    content: const Text('Only invited people can read this file.'),
    builder: (context, anchor) => CivicButton.secondary(
      expand: false,
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
  );
}
```
