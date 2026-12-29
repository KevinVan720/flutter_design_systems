# Hover card: `NeumorphicHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`NeumorphicTooltip`](tooltip.md) for a few words about a control.
- [`NeumorphicPopover`](popover.md) for something people open with a press.

## How it is made

`NeumorphicHoverCard(…)`

- `required Widget child`: The named link that anchors the preview.
- `required Widget content`: Supplies the profile information shown on hover.
- `String? semanticLabel`: What a screen reader calls the preview.
- `double width = 300`: Maximum width of the preview.
- `Duration openDelay = const Duration(milliseconds: 600)`: Sets how long the pointer rests before the card opens.

Used with it: [`NeumorphicLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Activate her name to read the same detail in the page.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicHoverCard(
        content: const Text('Design lead in Toronto.'),
        child: NeumorphicLink(
          child: Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
