# Search field: `WeSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`WeCombobox`](combobox.md) for one answer in a form, from a long list.
- [`showWeCommandPalette`](command-palette.md) for finding a command by its name.
- [`WeTextField`](text-field.md) for an answer that is kept.

## How it is made

`WeSearchField(…)`

- `TextEditingController? controller`: Its text; its own when null.
- `FocusNode? focusNode`: Its focus; its own when null.
- `String? labelText`: Its name, over it.
- `String? hintText`: Words in the empty field.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one; "Search" in the reader's language when null.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text on Enter.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when the page opens.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeSearchField(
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
