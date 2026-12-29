# Popover: `WePopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`WeTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`WeMenu`](menu.md) for a list of commands.
- [`showWeDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`WePopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `required Widget Function(BuildContext, void Function()) content`: Builds what is on it; `close` closes it.
- `String? semanticLabel`: Its name for a screen reader.
- `double width = 320`: How wide it is at most.
- `bool alignEnd = false`: Whether it ends where its button ends, as at the end of a page, and does not begin where that begins.

Used with it: [`WeButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => WePopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => WeButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
