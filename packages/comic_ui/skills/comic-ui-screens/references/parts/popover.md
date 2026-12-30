# Popover: `ComicPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`ComicTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`ComicMenuAnchor`](menu.md) for a list of commands.
- [`ComicDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`ComicPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) anchorBuilder`: Builds the control that opens the popover.
- `required Widget Function(BuildContext, void Function()) builder`: Supplies the note inside the open panel.
- `RawPopoverSide side = RawPopoverSide.below`: The side it prefers.
- `RawPopoverAlign align = RawPopoverAlign.start`: Aligns the panel with its anchor.
- `double width = 320`: Sets the preferred width of the open panel.
- `String? semanticLabel`: Names the panel for assistive technology.
- `MenuController? controller`: Opens and closes the panel; null creates one.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.

Used with it: [`ComicButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => ComicPopover(
    semanticLabel: 'Sharing details',
    anchorBuilder: (_, anchor) =>
        ComicButton(onPressed: anchor.toggle, child: Text('Sharing details')),
    builder: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
