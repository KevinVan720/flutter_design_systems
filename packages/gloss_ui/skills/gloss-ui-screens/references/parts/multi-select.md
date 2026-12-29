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
- `RawOptionSearch<T>? search`: Finds the suggestions for a query itself.
- `T? Function(String)? onCreate`: Makes a tag of typed words; null: only suggestions become tags.
- `String Function(T)? displayStringForOption`: A value's words; null: its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether a suggestion can be taken; null: all can.
- `int? maxTags`: The most tags it holds.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `TextEditingController? controller`: The text, when the caller reads or sets them; null: the field keeps its own.
- `FocusNode? focusNode`: The focus, when the caller moves it; null: the field keeps its own.
- `Widget? label`: Custom label content.
- `String? labelText`: Names the collection of selected tags.
- `Widget? hint`: Custom hint content.
- `String? hintText`: What the empty field says.
- `Widget? helper`: Custom helper content.
- `String? helperText`: Help under the well.
- `Widget? error`: Custom error content.
- `String? errorText`: What is wrong, under the well.
- `bool enabled = true`: Whether it takes input.
- `String? semanticLabel`: What a screen reader calls it; null: `labelText`.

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
