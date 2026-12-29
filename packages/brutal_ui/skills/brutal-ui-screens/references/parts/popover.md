# Popover: `BrutalPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`BrutalTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`BrutalMenu`](menu.md) for a list of commands.
- [`BrutalDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`BrutalPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the control that opens the popover.
- `required Widget Function(BuildContext, void Function()) content`: Supplies the note inside the open panel.
- `double width = 320`: Sets the preferred width of the open panel.
- `String? semanticLabel`: Names the panel for assistive technology.
- `bool alignEnd = false`: Whether its end lines up with the button's end (a button at a page's end) instead of its start with the start.

Used with it: [`BrutalButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => BrutalPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        BrutalButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
