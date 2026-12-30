# Popover: `NeumorphicPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`NeumorphicTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`showNeumorphicMenu`](menu.md) for a list of commands.
- [`NeumorphicDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`NeumorphicPopover(…)`

- `required String semanticLabel`: Names the panel for assistive technology.
- `required Widget Function(BuildContext, void Function()) trigger`: Builds the control that opens the popover.
- `required Widget content`: Supplies the note inside the open panel.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the button where it opens; the opposite one when there is no space.
- `RawPopoverAlign align = RawPopoverAlign.start`: Aligns the panel with its anchor.
- `double width = 288`: Sets the preferred width of the open panel.

Used with it: [`NeumorphicButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicPopover(
    semanticLabel: 'Sharing details',
    trigger: (_, toggle) =>
        NeumorphicButton(onPressed: toggle, child: Text('Sharing details')),
    content: const Text('Only invited people can read this file.'),
  );
}
```
