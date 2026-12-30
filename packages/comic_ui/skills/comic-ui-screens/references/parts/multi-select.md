# Multi-select: `ComicMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`ComicCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`ComicSelect`](select.md) for one answer.
- [`ComicChip`](chips.md) for a few filters above a list.

## How it is made

`ComicMultiSelect<T>(…)`

- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>> onChanged`: Receives the updated collection after an addition or removal.
- `Iterable<T> options = const []`: Labels available to attach.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds suggestions for the typed words, in place of filtering `options`.
- `Duration? debounceDuration`: How long typing rests before `search` runs: one search a pause, not one a letter.
- `String Function(T)? displayStringForOption`: A value's words; `toString` when null.
- `T? Function(String)? onCreate`: Makes a value of typed words, or null to refuse them; null takes suggestions only.
- `String? labelText`: Names the collection of selected tags.
- `String? hintText`: The placeholder in the typing row while it is empty, under the chosen tags too, until `maxTags` are chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool enabled = true`: Whether it can be used.
- `int? maxTags`: The most tags it takes; null for no limit.
- `bool Function(T)? isOptionEnabled`: Whether a suggestion can be taken; null: all can.
- `FocusNode? focusNode`: The editor's caller-owned focus.
- `bool autofocus = false`

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicMultiSelect<String>(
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
