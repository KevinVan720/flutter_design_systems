# Popover: `CarbonPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`CarbonTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`CarbonMenu`](menu.md) for a list of commands.
- [`CarbonDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`CarbonPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: The key that opens it: given the toggle and whether it is open.
- `required Widget Function(BuildContext, void Function()) content`: What it holds, given a way to close it.
- `RawPopoverSide side = RawPopoverSide.below`: Which side of the key it floats on.
- `RawPopoverAlign align = RawPopoverAlign.center`: Which edges of the panel and its key meet: their middles, as Carbon sets them.
- `double? width`: Its width; null: the style's `RawStyle.fixedSize` width, else as wide as what it holds, up to Carbon's 368.
- `String? semanticLabel`: What a screen reader calls it.

Used with it: [`CarbonButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CarbonPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        CarbonButton(onPressed: toggle, child: const Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
