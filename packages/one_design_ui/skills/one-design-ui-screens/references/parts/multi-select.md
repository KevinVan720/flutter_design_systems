# Multi-select: `OneTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`OneCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`OneSelect`](select.md) for one answer.
- [`OneChip`](chips.md) for a few filters above a list.

## How it is made

`OneTagInput<T>(…)`

- `required List<T> values`: The chosen tags.
- `required ValueChanged<List<T>> onChanged`: Called with the new list of tags.
- `Iterable<T> options = const []`: The suggestions. Typing filters them.
- `String Function(T) displayStringForOption = _words`: The text of a tag.
- `T? Function(String)? onCreate`: Makes a tag from the typed text. Without it only `options` can be chosen.
- `int? maxTags`: The largest number of tags.
- `List<String> separators = const [',']`: Characters that finish a tag when typed, such as a comma.
- `TextEditingController? controller`: The controller of the text. By default the field has its own.
- `FocusNode? focusNode`: The focus node of the field.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint in an empty field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The line under the field turns red.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether the field can be used.
- `OneStyle? tagStyle`: The style of the tags, over `OneThemeData.chipStyle`: the background and the text.
- `OneStyle? menuStyle`: The style of the list, over `OneThemeData.menuStyle`.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneTagInput<String>(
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
