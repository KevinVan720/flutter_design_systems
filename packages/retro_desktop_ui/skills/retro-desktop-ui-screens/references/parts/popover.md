# Popover: `RetroDesktopPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`RetroDesktopTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`RetroDesktopMenuAnchor`](menu.md) for a list of commands.
- [`RetroDesktopDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`RetroDesktopPopover(…)`

- `required WidgetBuilder content`: Builds the note in the open window.
- `Widget? label`: The label on the built-in button.
- `Widget? icon`: The button's glyph.
- `Widget Function(BuildContext, void Function(), bool)? anchorBuilder`: Draws your own anchor; call `toggle` on its press.
- `double width = 280`: Sets the preferred width of the open panel.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which edge of the control it keeps to: the end for one at the end of a page.
- `String? semanticLabel`: Names the open popover.

Used with it: [`RetroDesktopSurface`](page.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopPopover(
      label: Text('Sharing details'),
      semanticLabel: 'Sharing details',
      content: (_) => const Text('Only invited people can read this file.'),
    ),
  );
}
```
