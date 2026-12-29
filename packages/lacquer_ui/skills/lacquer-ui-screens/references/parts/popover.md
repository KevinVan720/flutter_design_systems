# Popover: `LacquerPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`LacquerTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`LacquerMenu`](menu.md) for a list of commands.
- [`LacquerDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`LacquerPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: The key that opens it: given the toggle and whether it is open.
- `required Widget Function(BuildContext, void Function()) content`: What it holds, given a way to close it.
- `RawPopoverSide side = RawPopoverSide.below`: Which side of the key it floats on.
- `double width = 280`: Its width.
- `String? semanticLabel`: What a screen reader calls it.
- `bool alignEnd = false`: Whether it lines up with the key's end rather than its start: for a key at the end of a page.

Used with it: [`LacquerButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => LacquerPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        LacquerButton(onPressed: toggle, child: const Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
