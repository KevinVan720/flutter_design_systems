# Multi-select: `SketchTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`SketchCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`SketchSelect`](select.md) for one answer.
- [`SketchChip`](chips.md) for a few filters above a list.

## How it is made

`SketchTagInput<T>(…)`

- `required List<T> values`: The tags.
- `required ValueChanged<List<T>> onChanged`: Called with the new tags.
- `Iterable<T> options = const []`: What it offers.
- `T? Function(String)? onCreate`: Makes a tag of typed text; null takes options only.
- `String Function(T) displayStringForOption = _defaultLabel`: A tag's label.
- `Widget Function(BuildContext, T)? optionBuilder`: Builds the row of an option in the list, in place of its text.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Text shown while no text is typed.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: Help under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: What is wrong, under it.
- `Widget? error`: A widget in place of `errorText`.
- `int? maxTags`: The most tags it takes.
- `FocusNode? focusNode`: Its focus node.
- `SketchStyle? menuStyle`: The style of the list; it overrides `SketchThemeData.menuStyle`.

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchTagInput<String>(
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
