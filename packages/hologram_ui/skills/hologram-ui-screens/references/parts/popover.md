# Popover: `HologramPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`HologramTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`HologramMenu`](menu.md) for a list of commands.
- [`showHologramDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`HologramPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the control that opens it, given its anchor: `anchor.toggle` opens and closes it.
- `required Widget Function(BuildContext, void Function()) content`: What it holds, given a way to close it.
- `String? semanticLabel`: What a screen reader calls it.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with what opens it: with its start, its middle or its end.
- `double width = 300`: Its widest; a narrow window takes it in.

Used with it: [`HologramButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => HologramPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => HologramButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, _) => const Text('Only invited people can read this file.'),
  );
}
```
