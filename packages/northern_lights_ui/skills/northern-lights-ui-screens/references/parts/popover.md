# Popover: `AuroraPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`AuroraTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`AuroraMenu`](menu.md) for a list of commands.
- [`showAuroraDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`AuroraPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens the popover. It is given a `RawOverlayAnchor` to open and close the popover with.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content. It is given a function that closes the popover.
- `String? semanticLabel`: The name of the popover, for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with what opens it: with its start, its middle or its end.
- `double width = 320`: The width of the popover.

Used with it: [`AuroraButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => AuroraPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => AuroraButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
