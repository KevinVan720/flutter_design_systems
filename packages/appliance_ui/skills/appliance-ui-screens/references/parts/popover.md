# Popover: `AppliancePopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`ApplianceTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`ApplianceMenu`](menu.md) for a list of commands.
- [`ApplianceDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`AppliancePopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the control that opens the popover.
- `required Widget Function(BuildContext, void Function()) content`: Supplies the note inside the open panel.
- `String? semanticLabel`: Names the panel for assistive technology.
- `double width = 300`: Sets the preferred width of the open panel.
- `bool alignEnd = false`: Whether it lines up with the end of the button instead of its start, as for a button at the end of a page.

Used with it: [`ApplianceButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => AppliancePopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => ApplianceButton(
      onPressed: anchor.toggle,
      child: Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
