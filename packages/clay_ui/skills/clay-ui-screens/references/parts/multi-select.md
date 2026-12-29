# Multi-select: `ClayTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`ClayCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`ClaySelect`](select.md) for one answer.
- [`ClayChip`](chips.md) for a few filters above a list.

## How it is made

`ClayTagInput<T>(…)`

- `required List<T> values`: The tags.
- `required ValueChanged<List<T>> onChanged`: The new tags; a disabled input ignores it.
- `Iterable<T> options = const []`: Suggestions, filtered by the text typed.
- `RawOptionSearch<T>? search`: Finds the suggestions for a query itself.
- `T? Function(String)? onCreate`: Makes a tag of typed words; null: only suggestions become tags.
- `String Function(T)? displayStringForOption`: A value's words; null: its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether a suggestion can be taken; null: all can.
- `int? maxTags`: The most tags it holds.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `TextEditingController? controller`: The text, when the caller reads or sets them.
- `FocusNode? focusNode`
- `String? labelText`: The label above the field.
- `Widget? label`: The label above the field, as a widget: a `Text` takes Clay lettering.
- `String? hintText`: What the empty field says.
- `Widget? hint`: The hint in the empty field, as a widget.
- `String? helperText`: Help under the well.
- `Widget? helper`: Help under the field, as a widget.
- `String? errorText`: What is wrong, under the well.
- `Widget? error`: What is wrong, as a widget, in the danger text colour; it replaces the help.
- `bool enabled = true`: Whether it takes words.
- `String? semanticLabel`: What a screen reader calls it; null: `labelText`.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayTagInput<String>(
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
