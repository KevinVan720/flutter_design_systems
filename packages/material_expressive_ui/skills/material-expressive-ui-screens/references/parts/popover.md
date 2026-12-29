# Popover: `ExpressivePopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`ExpressiveTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`ExpressiveMenu`](menu.md) for a list of commands.
- [`ExpressiveDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`ExpressivePopover(…)`

- `required WidgetBuilder content`: Supplies the note inside the open panel.
- `Widget? child`: The anchor, opening the popover on `trigger`.
- `Widget Function(BuildContext, ExpressiveMenuController)? builder`: Builds the control that opens the popover.
- `ExpressiveMenuTrigger trigger = ExpressiveMenuTrigger.tap`: How the popover is opened from its anchor.
- `ExpressiveMenuPosition position = ExpressiveMenuPosition.below`: Places the popover relative to its anchor.
- `EdgeInsetsGeometry padding = const EdgeInsets.all(ExpressiveSpacing.s16)`: The padding around the content on the surface.
- `String? label`: Names the panel for assistive technology.
- `ExpressiveMenuController? controller`: Opens and closes the popover from outside, if given.

## Its pieces

`ExpressiveMenuController()`

`ExpressiveMenuPosition`: `below`, `above`, `start`, `end`

`ExpressiveMenuTrigger`: `tap`, `longPress`

Used with it: [`ExpressiveFilledButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => ExpressivePopover(
    label: 'Sharing details',
    builder: (_, popover) => ExpressiveFilledButton(
      onPressed: popover.toggle,
      child: Text('Sharing details'),
    ),
    content: (_) => const Text('Only invited people can read this file.'),
  );
}
```
