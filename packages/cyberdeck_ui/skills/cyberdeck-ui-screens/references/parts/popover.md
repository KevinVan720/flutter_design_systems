# Popover: `CyberdeckPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`CyberdeckTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`CyberdeckMenu`](menu.md) for a list of commands.
- [`CyberdeckDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`CyberdeckPopover(…)`

- `required RawOverlayAnchorBuilder anchorBuilder`: Builds the anchor widget that opens the popover.
- `required RawPopoverOverlayBuilder overlayBuilder`: Builds the content inside the cut popover panel.
- `MenuController? controller`: Optional controller to open or close programmatically.
- `RawPopoverPlacement placement`: Placement relative to the anchor.
- `String? semanticLabel`: Semantic name for the popover surface.

Used with it: [`CyberdeckButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckPopover(
    semanticLabel: 'Sharing details',
    anchorBuilder: (_, anchor) => CyberdeckButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    overlayBuilder: (_, _) =>
        const Text('Only invited people can read this file.'),
  );
}
```
