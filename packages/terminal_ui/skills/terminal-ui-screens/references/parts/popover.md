# Popover: `TermPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`TermTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`TermMenu`](menu.md) for a list of commands.
- [`TermDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`TermPopover(…)`

- `required RawOverlayAnchorBuilder anchorBuilder`: Builds the trigger for the panel.
- `required WidgetBuilder builder`: Builds the note inside the panel.
- `Widget? title`: Heading of the anchored pane.
- `int cols = 36`: The most cells across it takes.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with what opened it: at the end for a button at the end of a page.
- `String? semanticLabel`: What a screen reader calls it.

Used with it: [`TermButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => TermPopover(
    title: Text('Sharing details'),
    anchorBuilder: (_, anchor) =>
        TermButton(label: Text('Sharing details'), onPressed: anchor.toggle),
    builder: (_) => const Text('Only invited people can read this file.'),
  );
}
```
