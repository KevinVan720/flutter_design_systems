# Popover: `FrostedPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`FrostedTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`FrostedMenu`](menu.md) for a list of commands.
- [`FrostedDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`FrostedPopover(…)`

- `required Widget Function(BuildContext, MenuController, Widget?) builder`: Builds the trigger with the overlay controller.
- `required Widget content`: The note displayed in the popover.
- `Widget? child`: A widget for `builder` that isn't built again with the control.
- `double width = 288`: The width of the panel.
- `RawPopoverPlacement placement`: The side of the control and the distance from it.
- `String? semanticLabel`: Names the panel.
- `MenuController? controller`: Opens and closes the panel from outside; null uses its own.
- `ValueChanged<bool>? onOpenChanged`: Called with whether the panel is open.

Used with it: [`FrostedButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => FrostedPopover(
    semanticLabel: 'Sharing details',
    builder: (_, controller, child) => FrostedButton.glass(
      child: Text('Sharing details'),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
    content: const Text('Only invited people can read this file.'),
  );
}
```
