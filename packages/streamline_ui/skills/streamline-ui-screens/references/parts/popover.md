# Popover: `StreamlinePopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`StreamlineTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`StreamlineMenu`](menu.md) for a list of commands.
- [`showStreamlineDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`StreamlinePopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the anchor; its `RawOverlayAnchor` opens, closes and toggles the popover.
- `required Widget Function(BuildContext, void Function()) content`: Builds the popover's content, given a callback that closes it.
- `String? semanticLabel`: Names the popover for a screen reader.
- `double width = 320`: The plate's width.
- `RawPopoverAlign align = RawPopoverAlign.start`: The edge of what opens it that it lines up with: its start, or its end where it stands at the end of a page.

Used with it: [`StreamlineButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => StreamlinePopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => StreamlineButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
