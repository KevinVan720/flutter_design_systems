# Tag: `AuroraTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`AuroraBadge`](badge.md) for a number.
- [`AuroraChip`](chips.md) for a filter people press.
- [`AuroraBanner`](banner.md) for a state of the whole page.

## How it is made

`AuroraTag(…)`

- `required Widget label`: The text of the tag.
- `Widget? icon`: An icon before the text.
- `bool active = false`: Whether something is going on now. An active tag lights up.
- `AuroraTone tone = AuroraTone.neutral`: The kind of tag: neutral, success, warning or danger.

## Its pieces

`AuroraTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`AuroraButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? AuroraTone.success : AuroraTone.neutral,
        ),
        const SizedBox(height: 12),
        AuroraButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
