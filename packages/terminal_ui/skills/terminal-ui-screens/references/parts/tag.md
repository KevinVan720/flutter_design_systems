# Tag: `TermTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`TermBadge`](badge.md) for a number.
- [`TermChip`](chips.md) for a filter people press.
- [`TermBanner`](banner.md) for a state of the whole page.

## How it is made

`TermTag(…)`

- `required Widget label`: The visible tag text.
- `TermTone tone = TermTone.neutral`: Sets the semantic colour treatment.
- `VoidCallback? onDeleted`: Runs when the reader removes the tag.
- `bool focused = false`: Whether the keyboard is on it (in a tag input): drawn in inverse accent.

## Its pieces

`TermTone`: `neutral`, `info`, `success`, `warning`, `error`

Used with it: [`TermButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermTag(label: Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        TermButton(
          label: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
