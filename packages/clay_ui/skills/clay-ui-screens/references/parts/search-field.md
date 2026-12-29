# Search field: `ClaySearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`ClayCombobox`](combobox.md) for one answer in a form, from a long list.
- [`ClayCommandPalette`](command-palette.md) for finding a command by its name.
- [`ClayTextField`](text-field.md) for an answer that is kept.

## How it is made

`ClaySearchField(…)`

- `TextEditingController? controller`: The text, when the caller reads or sets them; null: the field keeps its own.
- `FocusNode? focusNode`
- `String? hintText`: What the empty field says; null: "Search".
- `Widget? hint`: The hint in the empty field, as a widget.
- `ValueChanged<String>? onChanged`: Each change of the query, and '' when it is cleared.
- `ValueChanged<String>? onSubmitted`: Enter.
- `bool enabled = true`: Whether it takes words.
- `bool autofocus = false`: Whether it takes the focus when it first shows.
- `String? semanticLabel`: What a screen reader calls it; null: hint.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClaySearchField(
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
