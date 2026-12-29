# Search field: `GlossSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`GlossCombobox`](combobox.md) for one answer in a form, from a long list.
- [`GlossCommandPalette`](command-palette.md) for finding a command by its name.
- [`GlossTextField`](text-field.md) for an answer that is kept.

## How it is made

`GlossSearchField(…)`

- `TextEditingController? controller`: The text, when the caller reads or sets them; null: the field keeps its own.
- `FocusNode? focusNode`: The focus, when the caller moves it; null: the field keeps its own.
- `Widget? hint`: Custom hint content.
- `String? hintText`: Prompt shown before a query is entered.
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Enter: search now.
- `bool enabled = true`: Whether it takes input.
- `bool autofocus = false`: Whether it takes the focus when it first shows.
- `String? semanticLabel`: What a screen reader calls it; null: `hintText`.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossSearchField(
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
