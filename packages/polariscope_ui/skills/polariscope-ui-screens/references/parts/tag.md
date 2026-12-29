# Tag: `PolariscopeTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`PolariscopeBadge`](badge.md) for a number.
- [`PolariscopeChip`](chips.md) for a filter people press.
- [`PolariscopeBanner`](banner.md) for a state of the whole page.

## How it is made

`PolariscopeTag(…)`

- `required String label`: The tag's words.
- `PolariscopeTone tone = PolariscopeTone.neutral`: A dot of status ink before the words: neutral shows none.
- `Widget? icon`: A glyph before the words.
- `VoidCallback? onDeleted`: Shows a remove key; called when it is pressed.

## Its pieces

`PolariscopeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`PolariscopeButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeTag(
          label: published ? 'Published' : 'Draft',
          tone: published ? PolariscopeTone.success : PolariscopeTone.neutral,
        ),
        const SizedBox(height: 12),
        PolariscopeButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
