# Multi-select: `LacquerTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`LacquerCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`LacquerSelect`](select.md) for one answer.
- [`LacquerChip`](chips.md) for a few filters above a list.

## How it is made

`LacquerTagInput<T>(…)`

- `required List<T> values`: The tags, in order.
- `required ValueChanged<List<T>> onChanged`: Called with the new tags; a disabled input ignores it.
- `Iterable<T> options = const []`: Suggestions, filtered by the text typed.
- `RawOptionSearch<T>? search`: Finds the suggestions for a query itself.
- `T? Function(String)? onCreate`: Makes a tag of typed text, or null to refuse them; null: only suggestions become tags.
- `String Function(T)? displayStringForOption`: A value's text; null: its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether a suggestion can be taken; null: all can.
- `int? maxTags`: The most tags it holds; null: any.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `TextEditingController? controller`: The line's text, when the caller reads or sets them.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Text shown while it holds no tag.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it.
- `bool enabled = true`: Whether it takes input.
- `String? semanticLabel`: Its name to a screen reader; null: `labelText`.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTagInput<String>(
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
