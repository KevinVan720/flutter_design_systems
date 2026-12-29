# Popover: `SketchPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`SketchTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`SketchMenu`](menu.md) for a list of commands.
- [`SketchDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`SketchPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: The key that opens it: given the toggle and whether it is open.
- `required Widget Function(BuildContext, void Function()) content`: What it holds, given a way to close it.
- `RawPopoverSide side = RawPopoverSide.below`: Which side of the key it floats on.
- `bool alignEnd = false`: Whether it lines up with the key's end rather than its start, as for a key at the end of a page.
- `double? width`: Its width.
- `String? semanticLabel`: What a screen reader calls it.

Used with it: [`SketchButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => SketchPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        SketchButton(onPressed: toggle, child: const Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
