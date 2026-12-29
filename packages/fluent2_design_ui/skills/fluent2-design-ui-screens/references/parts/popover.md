# Popover: `Fluent2Popover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`Fluent2Tooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`Fluent2Menu`](menu.md) for a list of commands.
- [`Fluent2Dialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`Fluent2Popover(…)`

- `required String semanticLabel`: Names the panel for assistive technology.
- `required Widget Function(BuildContext, void Function()) trigger`: Builds the control that opens the popover.
- `required Widget content`: Supplies the note inside the open panel.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the trigger it opens on; it flips where there's no space.
- `RawPopoverAlign align = RawPopoverAlign.start`: Aligns the panel with its anchor.
- `double width = 288`: Sets the preferred width of the open panel.
- `Fluent2FlyoutAppearance appearance = Fluent2FlyoutAppearance.neutral`: Fluent's surface: neutral, brand or inverted.
- `Fluent2FlyoutSize size = Fluent2FlyoutSize.medium`: Its padding, Fluent's `size`.
- `bool openOnHover = false`: Whether a resting pointer, keyboard focus or a long press on the trigger opens it (a hover card), rather than a press.
- `Duration mouseLeaveDelay = const Duration(milliseconds: 500)`: How long a hover card stays once the pointer leaves the trigger and the card, Fluent's `mouseLeaveDelay`.

## Its pieces

`Fluent2FlyoutAppearance`: `neutral`, `brand`, `inverted`

`Fluent2FlyoutSize`: `small`, `medium`, `large`

Used with it: [`Fluent2Button`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Popover(
    semanticLabel: 'Sharing details',
    trigger: (_, toggle) =>
        Fluent2Button(onPressed: toggle, child: Text('Sharing details')),
    content: const Text('Only invited people can read this file.'),
  );
}
```
