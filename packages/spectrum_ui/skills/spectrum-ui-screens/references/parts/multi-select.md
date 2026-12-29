# Multi-select: `SpectrumTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`SpectrumCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`SpectrumPicker`](select.md) for one answer.
- [`SpectrumTag`](chips.md) for a few filters above a list.

## How it is made

`SpectrumTagInput<T>(…)`

- `required List<T> values`: The chosen tags.
- `required ValueChanged<List<T>> onChanged`: Called with the new list of tags.
- `Iterable<T> options = const []`: The suggestions. Typing filters them.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the suggestions for the typed text itself, for example on a server. The list says while they load, and offers "Try again" if they do not come.
- `Duration? debounceDuration`: How long typing pauses before `search` runs. By default it runs at every letter.
- `String Function(T) displayStringForOption = _words`: The text of a tag.
- `T? Function(String)? onCreate`: Makes a tag from the typed text. Without it only `options` can be chosen.
- `int? maxTags`: The largest number of tags.
- `List<String> separators = const [',']`: Characters that finish a tag when typed, such as a comma.
- `TextEditingController? controller`: The controller of the text. By default the field has its own.
- `FocusNode? focusNode`: The focus node of the field.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint in an empty field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The outline turns red.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether the field can be used.
- `SpectrumSize? size`: How large it is; its form's size when null, and medium outside one.
- `SpectrumStyle? tagStyle`: The tags' look over `SpectrumThemeData.tagStyle`: the faces and the words.
- `SpectrumStyle? menuStyle`: The list's look over `SpectrumThemeData.menuStyle`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumTagInput<String>(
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
