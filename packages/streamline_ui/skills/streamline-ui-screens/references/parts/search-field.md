# Search field: `StreamlineSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`StreamlineCombobox`](combobox.md) for one answer in a form, from a long list.
- [`showStreamlineCommandPalette`](command-palette.md) for finding a command by its name.
- [`StreamlineTextField`](text-field.md) for an answer that is kept.

## How it is made

`StreamlineSearchField(…)`

- `TextEditingController? controller`: The text; the field keeps its own when null.
- `FocusNode? focusNode`: Its focus node.
- `String? label`: Its name, above it.
- `String? hintText`: What shows while it is empty.
- `String? semanticLabel`: What a screen reader calls it; "Search" when there is no `label`.
- `ValueChanged<String>? onChanged`: Called as the text changes (with '' when cleared).
- `VoidCallback? onEditingComplete`: Called on the keyboard's search key, before `onSubmitted`; given, the field keeps the focus.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's search key.
- `bool enabled = true`: Whether it takes input.
- `bool autofocus = false`: Whether it takes focus when it appears.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineSearchField(
          semanticLabel: 'Find a title',
          hintText: 'Search titles',
          onChanged: filter,
        ),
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
