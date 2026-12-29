# Tag: `BrutalTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`BrutalBadge`](badge.md) for a number.
- [`BrutalChip`](chips.md) for a filter people press.
- [`BrutalNotice`](banner.md) for a state of the whole page.

## How it is made

`BrutalTag(label, …)`

- `Widget label`: Supplies the displayed text.
- `BrutalTagTone tone = BrutalTagTone.plain`: How it reads.

## Its pieces

`BrutalTagTone`: `plain`, `strong`, `signal`, `danger`

Used with it: [`BrutalButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        BrutalButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
