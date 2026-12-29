# Hover card: `AntPopover.hover`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`AntTooltip`](tooltip.md) for a few words about a control.
- [`AntPopover`](popover.md) for something people open with a press.

## How it is made

`AntPopover.hover(…)`

- `required Widget child`: What the pointer rests on, for `AntPopover.hover`.
- `required Widget Function(BuildContext, void Function()) content`: Builds what is on it; `close` closes it.
- `Widget? title`: A short name at its top.
- `AntPlacement placement = AntPlacement.top`: Where it stands; across the button where there is no room.
- `double width = 336`: How wide it is at most.
- `bool arrow = true`: Whether an arrow points at the button.

Used with it: [`AntLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Activate her name to read the same detail in the page.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});
  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntPopover.hover(
        width: 200,
        content: (_, _) => const Text('Design lead in Toronto.'),
        child: AntLink(
          onPressed: () => setState(() => showProfile = !showProfile),
          child: const Text('Mara Chen'),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
