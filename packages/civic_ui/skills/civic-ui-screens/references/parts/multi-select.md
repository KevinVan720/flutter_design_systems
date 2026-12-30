# Multi-select: `CivicMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`CivicCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`CivicSelect`](select.md) for one answer.
- [`CivicChip`](chips.md) for a few filters above a list.

## How it is made

`CivicMultiSelect<T>(…)`

- `required List<T> values`: The answers chosen, in order.
- `required ValueChanged<List<T>> onChanged`: Receives the answers after one is added or removed.
- `Iterable<T> options = const []`: The answers offered; typing narrows them.
- `RawOptionSearch<T>? search`: Finds the options for the typed text, such as on a server, instead of `options`.
- `String Function(T)? displayStringForOption`: The text of an option; its `toString` when null.
- `String? labelText`: Asks the question.
- `String? helperText`: Says more under the question.
- `String? errorText`: The error text; null when there is no error.
- `String? hintText`: Shown while it is empty.
- `int? maxTags`: How many options can be selected; no limit when null.
- `String? deleteLabel`: Says the button that removes an answer.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`
- `bool enabled = true`: Whether it can be used.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:civic_ui/civic_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});
  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = ['Work'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicMultiSelect<String>(
        labelText: 'Labels',
        options: const ['Home', 'Travel', 'Work'],
        values: labels,
        onChanged: (next) => setState(() => labels = next),
      ),
      Text(labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}'),
    ],
  );
}
```
