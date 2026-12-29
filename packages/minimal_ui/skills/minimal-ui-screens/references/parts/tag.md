# Tag: `MinimalTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`MinimalBadge`](badge.md) for a number.
- [`MinimalChip`](chips.md) for a filter people press.
- [`MinimalBanner`](banner.md) for a state of the whole page.

## How it is made

`MinimalTag(label, …)`

- `Widget label`: What it says.
- `MinimalTone tone = MinimalTone.neutral`: Its tint, a MinimalTone: neutral, primary, success, warning, destructive.
- `Widget? icon`: A 12 px icon before the label, in the tone's colour.
- `MinimalTone? dot`: Sets the tone of the dot beside the label.

## Its pieces

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`

Used with it: [`MinimalButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalTag(
          Text(published ? 'Published' : 'Draft'),
          dot: published ? MinimalTone.success : MinimalTone.neutral,
        ),
        const SizedBox(height: 12),
        MinimalButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
