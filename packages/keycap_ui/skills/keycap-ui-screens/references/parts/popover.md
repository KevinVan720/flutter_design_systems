# Popover: `KeycapPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`KeycapTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`KeycapMenu`](menu.md) for a list of commands.
- [`KeycapDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`KeycapPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Draws the key that opens it.
- `required Widget Function(BuildContext, void Function()) content`: What it holds; `close` puts it away.
- `String? semanticLabel`: Its name, for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: Whether it is in line with the start, the middle or the end of the button.
- `double width = 300`: Its width.

Used with it: [`KeycapButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => KeycapPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => KeycapButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
