# Popover: `GlossPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`GlossTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`GlossMenu`](menu.md) for a list of commands.
- [`GlossDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`GlossPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the control that opens the popover.
- `required Widget Function(BuildContext, void Function()) content`: Supplies the note inside the open panel.
- `RawPopoverSide side = RawPopoverSide.below`: Chooses the preferred side of the anchor.
- `double width = 280`: Sets the preferred width of the open panel.
- `String? semanticLabel`: Names the panel for assistive technology.
- `bool alignEnd = false`: Whether it lines up with the key's end rather than its start: for a key at the end of a page.

Used with it: [`GlossButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => GlossPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        GlossButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
