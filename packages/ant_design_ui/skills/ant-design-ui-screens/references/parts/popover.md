# Popover: `AntPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`AntTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`AntDropdown`](menu.md) for a list of commands.
- [`showAntModal`](dialog.md) when the app needs an answer before anything else.

## How it is made

`AntPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor)? builder`: Builds the button.
- `required Widget Function(BuildContext, void Function()) content`: Builds what is on it; `close` closes it.
- `Widget? title`: A short name at its top.
- `String? semanticLabel`: Its name for a screen reader, where the `title` is not enough.
- `AntPlacement placement = AntPlacement.top`: Where it stands; across the button where there is no room.
- `double width = 336`: How wide it is at most.
- `bool arrow = true`: Whether an arrow points at the button.

`AntPopover.hover(…)`: A look ahead at what `child` stands for, while a pointer rests on it or it has keyboard focus: a person's card over their name. Also takes `required Widget child`. Without `builder`, `semanticLabel`.

## Its pieces

`AntPlacement`: `top`, `topStart`, `topEnd`, `bottom`, `bottomStart`, `bottomEnd`, `start`, `startTop`, `startBottom`, `end`, `endTop`, `endBottom`

Used with it: [`AntButton`](icon-button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => AntPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => AntButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
