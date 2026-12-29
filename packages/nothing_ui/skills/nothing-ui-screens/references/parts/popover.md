# Popover: `NothingPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`NothingTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`NothingMenu`](menu.md) for a list of commands.
- [`showNothingDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`NothingPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens the popover. It is given a `RawOverlayAnchor` to open and close the popover with.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content. It is given a function that closes the popover.
- `String? semanticLabel`: The name of the popover, for a screen reader.
- `double width = 320`: The width of the popover.
- `RawPopoverAlign align = RawPopoverAlign.start`: The edge of what opens it that it lines up with: its start, or its end where it stands at the end of a page.

Used with it: [`NothingButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => NothingPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => NothingButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
