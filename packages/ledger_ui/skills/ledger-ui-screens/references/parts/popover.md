# Popover: `LedgerPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`LedgerTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`LedgerMenu`](menu.md) for a list of commands.
- [`LedgerDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`LedgerPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) anchor`: Builds the control that opens the popover.
- `required Widget child`: Supplies the note inside the open panel.
- `required String semanticLabel`: Names the panel for assistive technology.
- `Widget? title`: The title of the card.
- `double width = 320`: Sets the preferred width of the open panel.
- `bool alignEnd = false`: Whether it is aligned with the end of the button instead of the start.

Used with it: [`LedgerButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => LedgerPopover(
    semanticLabel: 'Sharing details',
    anchor: (_, anchor) =>
        LedgerButton(Text('Sharing details'), onPressed: anchor.toggle),
    child: const Text('Only invited people can read this file.'),
  );
}
```
