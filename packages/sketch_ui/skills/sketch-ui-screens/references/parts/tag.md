# Tag: `SketchTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`SketchBadge`](badge.md) for a number.
- [`SketchChip`](chips.md) for a filter people press.
- [`SketchBanner`](banner.md) for a state of the whole page.

## How it is made

`SketchTag(…)`

- `required Widget label`: Its text.
- `SketchTone tone = SketchTone.neutral`: What it says about its thing.
- `Widget? icon`: A glyph in place of its tone's pip, in the pip's colour and `RawStyle.iconSize` (12 by default): a hash before an ID, where the neutral pip's dash would read as a minus.
- `String? semanticLabel`: Its name to a screen reader; null: `label`'s text.

## Its pieces

`SketchTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`SketchButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? SketchTone.success : SketchTone.neutral,
        ),
        const SizedBox(height: 12),
        SketchButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
