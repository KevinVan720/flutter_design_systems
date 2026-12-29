# Search field: `ApplianceSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`ApplianceCombobox`](combobox.md) for one answer in a form, from a long list.
- [`ApplianceCommandPalette`](command-palette.md) for finding a command by its name.
- [`ApplianceTextField`](text-field.md) for an answer that is kept.

## How it is made

`ApplianceSearchField(…)`

- `TextEditingController? controller`: The text's controller; one you give is yours to dispose.
- `FocusNode? focusNode`
- `String? hintText`: Prompt shown before a query is entered.
- `String? semanticLabel`: The field's name for a screen reader; null reads the reader's word ("Search").
- `String? clearLabel`: The clear key's name for a screen reader; null reads the reader's word ("Clear").
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Runs the search.
- `bool enabled = true`: Whether the field takes words.
- `bool autofocus = false`

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSearchField(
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
