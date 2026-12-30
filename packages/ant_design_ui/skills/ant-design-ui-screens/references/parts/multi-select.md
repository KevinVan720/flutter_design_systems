# Multi-select: `AntMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`AntCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`AntSelect`](select.md) for one answer.
- [`AntCheckableTag`](chips.md) for a few filters above a list.

## How it is made

`AntMultiSelect<T>(…)`

- `required List<T> values`: What it holds.
- `required ValueChanged<List<T>>? onChanged`: Called with what it holds as a tag comes or goes; null turns it off.
- `Iterable<T> options = const []`: The choices.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the choices for what is typed, in place of matching `options`. The list says that they are on their way, or that they did not come.
- `Duration? debounceDuration`: How long typing has to rest before `search` runs; at every letter when null.
- `String Function(T) displayStringForOption = _words`: A choice's words; typing is matched with them.
- `bool Function(T)? isOptionEnabled`: Whether an option can be selected; all can when null.
- `T? Function(String)? onCreate`: Makes a choice of what was typed, or null to refuse it; without it only `options` can be taken.
- `int? maxCount`: The most it holds; any number when null.
- `List<String> separators = const [',']`: The letters that end a tag, besides Enter.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: Its name, over it.
- `String? hintText`: What stands in it while it is empty.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `bool required = false`: Whether it must be filled in.
- `AntSize? size`: The size; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.
- `AntStyle? popupStyle`: The style of the list, over `AntThemeData.dropdownStyle`.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntMultiSelect<String>(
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
