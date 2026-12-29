# Multi-select: `NeumorphicMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`NeumorphicCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`NeumorphicSelect`](select.md) for one answer.
- [`NeumorphicChip`](chips.md) for a few filters above a list.

## How it is made

`NeumorphicMultiSelect<T>(…)`

- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>>? onChanged`: Receives the updated collection after an addition or removal.
- `List<T> options = const []`: Labels available to attach.
- `RawOptionSearch<T>? search`: Finds the options for what is typed, in place of filtering `options`: a search over the network or a database.
- `Duration? debounceDuration`: How long typing rests before `search` runs; null runs it at every change.
- `String? labelText`: Names the collection of selected tags.
- `String? hintText`: Placeholder text.
- `String Function(T)? displayStringForOption`: A value's text; `toString` by default.
- `bool Function(T)? isOptionEnabled`: Whether an option can be taken; one that cannot is shown out of use, and the keys pass over it.
- `T? Function(String)? onCreate`: Makes a value from typed text (Enter or a comma); null allows only `options`.
- `int? maxTags`: The most it holds.
- `String? errorText`: Validation text; non-null marks the field invalid.
- `String? helperText`: Supporting text under the groove.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicMultiSelect<String>(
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
