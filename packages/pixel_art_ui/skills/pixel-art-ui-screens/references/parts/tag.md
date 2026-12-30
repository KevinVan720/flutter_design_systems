# Tag: `PixelBadge`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`PixelChip`](chips.md) for a filter people press.
- [`PixelBanner`](banner.md) for a state of the whole page.

## How it is made

`PixelBadge(…)`

- `String? label`: Its word.
- `Widget? child`: What it pins to, as a count; null for a tag alone.
- `PixelBadgeTone tone = PixelBadgeTone.danger`: Its colour; neutral is the quiet key colour.
- `PixelIconData? icon`: A glyph before the word.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## Its pieces

`PixelBadgeTone`: `fill`, `neutral`, `success`, `warning`, `danger`, `info`

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelIconData`](drawn-in-pixels.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelBadge(
          label: published ? 'Published' : 'Draft',
          tone: published ? PixelBadgeTone.success : PixelBadgeTone.neutral,
        ),
        const PixelGapY(6),
        PixelButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
