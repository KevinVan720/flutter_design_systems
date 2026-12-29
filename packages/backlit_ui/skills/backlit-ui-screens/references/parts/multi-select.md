# Multi-select: `BacklitTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`BacklitCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`BacklitSelect`](select.md) for one answer.
- [`BacklitChip`](chips.md) for a few filters above a list.

## How it is made

`BacklitTagInput<T>(…)`

- `required List<T> values`: The tags.
- `required ValueChanged<List<T>> onChanged`: Called with the new list of tags.
- `Iterable<T> options = const []`: Suggestions, filtered by what is typed.
- `String Function(T) displayStringForOption = _words`: How a tag reads.
- `T? Function(String)? onCreate`: Turns typed words into a tag; null takes only `options`.
- `int? maxTags`: The most tags it holds.
- `List<String> separators = const [',']`: Typed characters that end a tag.
- `TextEditingController? controller`: The entry's text, when the caller holds it.
- `FocusNode? focusNode`: The entry's focus.
- `String? labelText`: The words over it.
- `String? hintText`: Shown while the entry is empty.
- `String? helperText`: Help under it.
- `String? errorText`: An error under it.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it takes tags.
- `BacklitStyle? tagStyle`: The tags' look over `BacklitThemeData.chipStyle`: the faces and the words.
- `BacklitStyle? menuStyle`: The list's look over `BacklitThemeData.menuStyle`.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitTagInput<String>(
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
