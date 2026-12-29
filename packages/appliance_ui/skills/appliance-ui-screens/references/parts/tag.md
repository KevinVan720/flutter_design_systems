# Tag: `ApplianceTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`ApplianceBadge`](badge.md) for a number.
- [`ApplianceChip`](chips.md) for a filter people press.
- [`ApplianceBanner`](banner.md) for a state of the whole page.

## How it is made

`ApplianceTag(label, …)`

- `Widget label`: Its text.
- `ApplianceTagTone tone = ApplianceTagTone.neutral`: What it says about its subject.

## Its pieces

`ApplianceTagTone`: `neutral`, `signal`, `ready`, `danger`

Used with it: [`ApplianceButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTag(
          Text(published ? 'Published' : 'Draft'),
          tone: published ? ApplianceTagTone.ready : ApplianceTagTone.neutral,
        ),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
