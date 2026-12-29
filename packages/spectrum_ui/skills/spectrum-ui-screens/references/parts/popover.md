# Popover: `SpectrumPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`SpectrumTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`SpectrumMenu`](menu.md) for a list of commands.
- [`showSpectrumDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`SpectrumPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens the popover. It is given a `RawOverlayAnchor` to open and close the popover with.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content. It is given a function that closes the popover.
- `String? semanticLabel`: The name of the popover, for a screen reader.
- `SpectrumPlacement placement = SpectrumPlacement.bottom`: Where it stands; across the button where there is no room.
- `bool alignEnd = false`: Whether its end stands under the end of what opened it, for a button at the end of a row.
- `double width = 336`: The width of the popover.
- `bool showsArrow = true`: Whether an arrow points at the button; without one it stands nearer, at the button's start.
- `EdgeInsetsGeometry padding = const EdgeInsets.all(8)`: The room round what is on it.

## Its pieces

`SpectrumPlacement`: `top`, `bottom`, `start`, `end`

Used with it: [`SpectrumButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => SpectrumPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => SpectrumButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
