# Tag: `LedgerTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`LedgerBadge`](badge.md) for a number.
- [`LedgerChip`](chips.md) for a filter people press.
- [`LedgerBanner`](banner.md) for a state of the whole page.

## How it is made

`LedgerTag(text, …)`

- `Widget text`: The tag's label, set in capitals.
- `LedgerTagTone tone = LedgerTagTone.plain`: How it is ringed.
- `double? maxTextScale = textScale`: The most its word grows with the reader's text: `LedgerTag.textScale` (130%) by default, null to follow the app's text all the way.

## Its pieces

`LedgerTagTone`: `plain`, `unread`

Used with it: [`LedgerButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        LedgerButton(
          Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
