# Popover: `BacklitPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`BacklitTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`BacklitMenu`](menu.md) for a list of commands.
- [`showBacklitDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`BacklitPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the anchor; its `RawOverlayAnchor` opens, closes and toggles the popover.
- `required Widget Function(BuildContext, void Function()) content`: Builds the popover's content, given a callback that closes it.
- `String? semanticLabel`: Names the popover for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with what opens it: with its start, its middle or its end.
- `double width = 320`: The panel's width.

Used with it: [`BacklitButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => BacklitPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => BacklitButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
