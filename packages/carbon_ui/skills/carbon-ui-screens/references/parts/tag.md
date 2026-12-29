# Tag: `CarbonTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`CarbonBadge`](badge.md) for a number.
- [`CarbonChip`](chips.md) for a filter people press.
- [`CarbonBanner`](banner.md) for a state of the whole page.

## How it is made

`CarbonTag(…)`

- `required Widget label`: Its text, in `label-01` on one line (a `Text` takes it).
- `CarbonTone tone = CarbonTone.neutral`: What it says about its thing, when no `type` is given.
- `CarbonTagType? type`: Carbon's colour; null: from `tone`.
- `CarbonTagSize size = CarbonTagSize.md`: Carbon's size.
- `IconData? icon`: A 16 icon before the label (Carbon's `renderIcon`).
- `VoidCallback? onClose`: Called by the close key; null: no close key.
- `String closeSemanticLabel = 'Dismiss'`: The close key's name to a screen reader.
- `bool enabled = true`: Whether it is on; off, it is `layer` with `text-disabled`.
- `String? semanticLabel`: Its name to a screen reader; null: `label`'s text.

## Its pieces

`CarbonTagSize`: `sm`, `md`, `lg`

`CarbonTagType`: `red`, `magenta`, `purple`, `blue`, `cyan`, `teal`, `green`, `gray`, `coolGray`, `warmGray`, `highContrast`, `outline`

`CarbonTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`CarbonButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? CarbonTone.success : CarbonTone.neutral,
        ),
        const SizedBox(height: 12),
        CarbonButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
