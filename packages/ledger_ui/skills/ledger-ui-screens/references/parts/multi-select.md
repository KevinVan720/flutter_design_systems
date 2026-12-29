# Multi-select: `LedgerMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`LedgerCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`LedgerSelect`](select.md) for one answer.
- [`LedgerChip`](chips.md) for a few filters above a list.

## How it is made

`LedgerMultiSelect<T>(…)`

- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>> onChanged`: Receives the updated collection after an addition or removal.
- `Iterable<T> options = const []`: Labels available to attach.
- `String? labelText`: Names the collection of selected tags.
- `String? hintText`: Text in the tertiary text colour while it is empty.
- `String? helperText`: The note under the rule.
- `String? errorText`: What is wrong, in the vermilion; it replaces `helperText`.
- `String Function(T)? displayStringForOption`: Each value's text; null: its `toString`.
- `T? Function(String)? onCreate`: Makes a value of typed text; null: only options are taken.
- `int? maxTags`: The most tags it takes; null: no limit.
- `bool enabled = true`: Whether it takes tags.
- `FocusNode? focusNode`

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = [];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LedgerMultiSelect<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const SizedBox(height: 12),
        Text(
          labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}',
        ),
      ],
    ),
  );
}
```
