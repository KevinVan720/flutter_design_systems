# Popover: `MinimalPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`MinimalTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`MinimalMenu`](menu.md) for a list of commands.
- [`MinimalDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`MinimalPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) anchor`: Builds the control that opens the popover.
- `required Widget Function(BuildContext, void Function()) content`: Supplies the note inside the open panel.
- `MinimalSide side = MinimalSide.bottom`: Chooses the preferred side of the anchor.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with the button along that side: at the end for a button at the end of a page.
- `double width = 280`: Sets the preferred width of the open panel.
- `String? semanticLabel`: Names the panel for assistive technology.

## Its pieces

`MinimalSide`: `top`, `bottom`, `start`, `end`

Used with it: [`MinimalButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => MinimalPopover(
    semanticLabel: 'Sharing details',
    anchor: (_, toggle, open) =>
        MinimalButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
