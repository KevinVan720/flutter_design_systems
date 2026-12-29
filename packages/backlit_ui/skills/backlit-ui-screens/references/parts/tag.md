# Tag: `BacklitTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`BacklitBadge`](badge.md) for a number.
- [`BacklitChip`](chips.md) for a filter people press.
- [`BacklitBanner`](banner.md) for a state of the whole page.

## How it is made

`BacklitTag(…)`

- `required Widget label`: The tag's words.
- `Widget? icon`: An icon before the words.
- `bool active = false`: Whether what it speaks of is going on: it glows.
- `BacklitTone tone = BacklitTone.neutral`: What it tells: neutral by default, or success, warning or danger, in its words.

## Its pieces

`BacklitTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`BacklitButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? BacklitTone.success : BacklitTone.neutral,
        ),
        const SizedBox(height: 12),
        BacklitButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
