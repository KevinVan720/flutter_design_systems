# Multi-select: `StreamlineMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`StreamlineCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`StreamlineSelect`](select.md) for one answer.
- [`StreamlineChip`](chips.md) for a few filters above a list.

## How it is made

`StreamlineMultiSelect<T>(…)`

- `required List<StreamlineSelectItem<T>> items`: The choices, each a `StreamlineSelectItem`.
- `required Set<T> values`: The chosen values.
- `required ValueChanged<Set<T>>? onChanged`: Called with the values chosen after a row flips; null turns it off.
- `String? label`: The engraved label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: Help below it.
- `String? errorText`: What is wrong, below it; the red jewel lights.
- `FocusNode? focusNode`: The focus node; null creates one.
- `StreamlineStyle? menuStyle`: The style of its list, over `StreamlineThemeData.menuStyle`.

## Its pieces

`StreamlineSelectItem<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `bool enabled = true`: Whether it can be chosen.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  static const options = ['Work', 'Home', 'Travel'];
  Set<String> labels = {'Work'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamlineMultiSelect<String>(
          label: 'Labels',
          hintText: 'No labels',
          items: [
            for (final o in options) StreamlineSelectItem(value: o, label: o),
          ],
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const SizedBox(height: 12),
        Text(
          labels.isEmpty
              ? 'No labels'
              : 'Draft labels: ${options.where(labels.contains).join(', ')}',
        ),
      ],
    ),
  );
}
```
