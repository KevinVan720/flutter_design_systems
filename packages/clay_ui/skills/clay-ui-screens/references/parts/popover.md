# Popover: `ClayPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`ClayTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`ClayMenu`](menu.md) for a list of commands.
- [`ClayDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`ClayPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: The key that opens it: given the toggle and whether it is open.
- `required Widget Function(BuildContext, void Function()) content`: What it holds, given a way to close it.
- `RawPopoverSide side = RawPopoverSide.below`: Which side of the key it floats on.
- `bool alignEnd = false`: Whether its end lines up with the button's end (a button at a page's end) instead of its start with the start.
- `double width = 280`: Its width.
- `String? semanticLabel`: What a screen reader calls it.

Used with it: [`ClayButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:clay_ui/clay_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => ClayPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        ClayButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
