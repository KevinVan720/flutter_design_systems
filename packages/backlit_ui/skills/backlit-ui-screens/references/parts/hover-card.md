# Hover card: `BacklitHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`BacklitTooltip`](tooltip.md) for a few words about a control.
- [`BacklitPopover`](popover.md) for something people open with a press.

## How it is made

`BacklitHoverCard(…)`

- `required WidgetBuilder card`: Builds the card's content.
- `double width = 300`: The card's width.
- `required Widget child`: What the card opens from: on hover, or when it takes focus.

Used with it: [`BacklitButton`](button.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Activate her name to read the same detail in the page.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: BacklitButton.text(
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
