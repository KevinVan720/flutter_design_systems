# Search field: `SketchSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`SketchCombobox`](combobox.md) for one answer in a form, from a long list.
- [`SketchCommandPalette`](command-palette.md) for finding a command by its name.
- [`SketchTextField`](text-field.md) for an answer that is kept.

## How it is made

`SketchSearchField(…)`

- `TextEditingController? controller`: Controls the text; the field keeps its own when null.
- `FocusNode? focusNode`: Its focus node.
- `String? hintText`: The hint shown while the field is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? labelText`: The label above the field.
- `Widget? label`: What the field is, drawn over it in place of `labelText`.
- `String? semanticLabel`: Its name for a screen reader when there is no `labelText`; the localized "Search" when both are null.
- `ValueChanged<String>? onChanged`: Called when the text changes (with an empty string when cleared).
- `ValueChanged<String>? onSubmitted`: Called when the reader submits.
- `bool enabled = true`: Whether it takes input.
- `bool autofocus = false`: Whether it takes focus when it first appears.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class FindTitle extends StatefulWidget {
  const FindTitle({super.key});

  @override
  State<FindTitle> createState() => _FindTitleState();
}

class _FindTitleState extends State<FindTitle> {
  static const titles = ['Field notes', 'Field guide', 'Travel diary'];
  String query = '';

  Iterable<String> get matches =>
      titles.where((title) => title.toLowerCase().contains(query));

  void filter(String value) =>
      setState(() => query = value.trim().toLowerCase());
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SketchSearchField(hintText: 'Search titles', onChanged: filter),
        const SizedBox(height: 12),
        Text(
          matches.isEmpty ? 'No matching titles' : matches.join('\n'),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
```
