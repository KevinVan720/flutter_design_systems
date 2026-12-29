# Multi-select: `BrutalTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`BrutalCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`BrutalSelect`](select.md) for one answer.
- [`BrutalChip`](chips.md) for a few filters above a list.

## How it is made

`BrutalTagInput<T>(…)`

- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>> onChanged`: Receives the updated collection after an addition or removal.
- `Iterable<T> options = const []`: Labels available to attach.
- `RawOptionSearch<T>? search`: Finds the suggestions for the text typed, in place of filtering `options`: a future for a search that takes time, which may fail.
- `Duration? debounceDuration`: How long typing rests before `search` runs; null runs it at every letter.
- `required String Function(T) displayStringForOption`: Each value's words.
- `T? Function(String)? onCreate`: Makes a value of words that match no option; null: only options.
- `String? labelText`: Names the collection of selected tags.
- `String? hintText`: The grey words in the empty field.
- `String? helperText`: Help under the box.
- `String? errorText`: What is wrong, under the box in red.
- `int? maxTags`: The most tags it holds.
- `bool enabled = true`: Whether it takes input.
- `bool Function(T)? isOptionEnabled`: Whether an option may be taken; a disabled option stands grey among the suggestions, the keys pass it by and neither a press nor Enter takes it.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          displayStringForOption: (name) => name,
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
