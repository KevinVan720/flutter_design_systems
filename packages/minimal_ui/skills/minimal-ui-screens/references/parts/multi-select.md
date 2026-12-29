# Multi-select: `MinimalMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`MinimalCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`MinimalSelect`](select.md) for one answer.
- [`MinimalChip`](chips.md) for a few filters above a list.

## How it is made

`MinimalMultiSelect<T>(…)`

- `required List<T> values`: Labels already on the draft.
- `ValueChanged<List<T>>? onChanged`: Receives the updated collection after an addition or removal.
- `Iterable<T> options = const []`: Labels available to attach.
- `String Function(T) displayStringForOption = _text`: A value's words.
- `T? Function(String)? onCreate`: Makes a value of free text, or null to refuse it; null takes only suggestions.
- `int? maxTags`: The most tags it takes; null for no limit.
- `String? labelText`: Names the collection of selected tags.
- `String? hintText`: What the empty field shows.
- `String? helperText`: A quiet line under the box; the `errorText` replaces it.
- `String? errorText`: The message under the box.
- `MinimalStyle? listStyle`: The list's panel style, over `components.menu`.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = ['Work'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MinimalMultiSelect<String>(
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
