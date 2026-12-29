# Popover: `HyperPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`HyperTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`HyperMenu`](menu.md) for a list of commands.
- [`showHyperDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`HyperPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens the popover. It is given a `RawOverlayAnchor` to open and close the popover with.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content. It is given a function that closes the popover.
- `String? semanticLabel`: The name of the popover, for a screen reader.
- `double width = 320`: The width of the popover.
- `RawPopoverAlign align = RawPopoverAlign.start`: The edge of what opens it that it lines up with: its start, or its end where it stands at the end of a page.

Used with it: [`HyperBackdrop`](page.md), [`HyperButton`](button.md), [`HyperScene`](page.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Center(
      child: HyperPopover(
        semanticLabel: 'Sharing details',
        builder: (_, anchor) => HyperButton(
          onPressed: anchor.toggle,
          child: const Text('Sharing details'),
        ),
        content: (_, close) =>
            const Text('Only invited people can read this file.'),
      ),
    ),
  );
}
```
