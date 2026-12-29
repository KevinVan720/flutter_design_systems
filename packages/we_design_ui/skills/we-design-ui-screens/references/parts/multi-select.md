# Multi-select: `WeTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`WeCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`WeSelect`](select.md) for one answer.
- [`WeChip`](chips.md) for a few filters above a list.

## How it is made

`WeTagInput<T>(…)`

- `required List<T> values`: What it holds.
- `required ValueChanged<List<T>> onChanged`: Called with what it holds as a tag comes or goes.
- `Iterable<T> options = const []`: What typing suggests.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the suggestions for what is typed, in place of matching `options`. The list says that they are on their way, or that they did not come.
- `Duration? debounceDuration`: How long typing has to rest before `search` runs; at every letter when null.
- `String Function(T) displayStringForOption = _words`: The words of a choice; typing is matched with them.
- `T? Function(String)? onCreate`: Makes a choice of what was typed, or null to refuse it; without it only `options` can be taken.
- `int? maxTags`: The most tags it takes; null: any number.
- `List<String> separators = const [',']`: The letters that end a tag, besides Enter.
- `TextEditingController? controller`: Its text; its own when null.
- `FocusNode? focusNode`: Its focus; its own when null.
- `String? labelText`: Its name, before what is in it.
- `String? hintText`: Words in the empty field.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `WeStyle? tagStyle`: The tags' look over `WeThemeData.chipStyle`: the grounds and the words.
- `WeStyle? menuStyle`: The list's look over `WeThemeData.menuStyle`.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeTagInput<String>(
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
