# Multi-select: `GlossTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`GlossCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`GlossSelect`](select.md) for one answer.
- [`GlossChip`](chips.md) for a few filters above a list.

## How it is made

`GlossTagInput<T>(…)`

- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>> onChanged`: Receives the updated collection after an addition or removal.
- `Iterable<T> options = const []`: Labels available to attach.
- `RawOptionSearch<T>? search`: Finds the suggestions for a text, in place of filtering `options`.
- `T? Function(String)? onCreate`: Turns text into a tag; null allows only suggestions.
- `String Function(T)? displayStringForOption`: A tag's text; its `toString` when null.
- `bool Function(T)? isOptionEnabled`: Whether a suggestion can be chosen; all can when null.
- `int? maxTags`: The most tags it holds.
- `Duration? debounceDuration`: How long typing has to pause before `search` runs; null runs it at once.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `Widget? label`: Custom label content.
- `String? labelText`: Names the collection of selected tags.
- `Widget? hint`: Custom hint content.
- `String? hintText`: Shown while it is empty.
- `Widget? helper`: Custom helper content.
- `String? helperText`: The help text under it.
- `Widget? error`: Custom error content.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; null uses `labelText`.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossTagInput<String>(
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
