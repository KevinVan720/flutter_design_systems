# Tag: `HologramChip`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`HologramBadge`](badge.md) for a number.
- [`HologramBanner`](banner.md) for a state of the whole page.

## How it is made

`HologramChip(…)`

- `required Widget label`: The words.
- `Widget? icon`: A glyph before the words.
- `bool selected = false`: Whether a filter chip is on.
- `ValueChanged<bool>? onSelected`: Null for a tag: it is a reading, not a control.
- `HologramTone? tone`: A status the tag speaks in: info, success, warning or danger.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramChip(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? HologramTone.success : null,
        ),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
