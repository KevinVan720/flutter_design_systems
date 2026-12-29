# Tag: `ComicTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`ComicBadge`](badge.md) for a number.
- [`ComicChip`](chips.md) for a filter people press.
- [`ComicBanner`](banner.md) for a state of the whole page.

## How it is made

`ComicTag(label, …)`

- `Widget label`: The word printed by this label.
- `ComicSpeaker? tone`: The semantic or surface tone of this component.
- `Widget? icon`: The optional icon beside the label.
- `bool iconEnd = false`: The icon after the word, for an arrow that says where a press goes.

## Its pieces

`ComicSpeaker`: `narrator`, `fact`, `currentUser`, `group`, `plain`

Used with it: [`ComicButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:comic_ui/comic_ui.dart';

class LabelDraft extends StatefulWidget {
  const LabelDraft({super.key});
  @override
  State<LabelDraft> createState() => _LabelDraftState();
}

class _LabelDraftState extends State<LabelDraft> {
  bool published = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ComicTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        ComicButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
