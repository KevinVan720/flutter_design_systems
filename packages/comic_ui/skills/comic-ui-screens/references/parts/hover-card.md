# Hover card: `ComicHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`ComicTooltip`](tooltip.md) for a few words about a control.
- [`ComicPopover`](popover.md) for something people open with a press.

## How it is made

`ComicHoverCard(…)`

- `required Widget child`: The named link that anchors the preview.
- `required Widget card`: Supplies the profile information shown on hover.
- `RawPopoverSide side = RawPopoverSide.below`: Chooses the preferred side of the anchor.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with `child`.
- `double width = 280`: Maximum width of the preview.
- `String? semanticLabel`: What a screen reader calls the card.
- `MenuController? controller`: Opens and closes the card from outside: a tap on `child` opens it on a phone, where no pointer rests; null keeps one of its own.

Used with it: [`ComicLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Activate her name to read the same detail in the page.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicHoverCard(
        card: const Text('Design lead in Toronto.'),
        child: ComicLink(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
