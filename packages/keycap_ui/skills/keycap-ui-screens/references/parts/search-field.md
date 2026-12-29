# Search field: `KeycapSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`KeycapCombobox`](combobox.md) for one answer in a form, from a long list.
- [`KeycapCommandPalette`](command-palette.md) for finding a command by its name.
- [`KeycapTextField`](text-field.md) for an answer that is kept.

## How it is made

`KeycapSearchField(…)`

- `TextEditingController? controller`: The text; the field keeps its own when null.
- `FocusNode? focusNode`: The field's focus node.
- `String? hintText`: The text in the empty field.
- `Widget? hint`: The hint as a widget, in place of `hintText`'s text.
- `String? semanticLabel`: The field's name for a screen reader; the kit's "Search" when null.
- `ValueChanged<String>? onChanged`: Called as the text change (and with '' when cleared).
- `ValueChanged<String>? onSubmitted`: Called when the reader submits.
- `bool autofocus = false`: Whether the field takes focus when it first appears.
- `bool enabled = true`: Whether the field is on.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapSearchField(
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
