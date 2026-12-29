# Search field: `LedgerSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`LedgerCombobox`](combobox.md) for one answer in a form, from a long list.
- [`LedgerCommandPalette`](command-palette.md) for finding a command by its name.
- [`LedgerTextField`](text-field.md) for an answer that is kept.

## How it is made

`LedgerSearchField(…)`

- `String? hintText`: Prompt on the search entry.
- `String? semanticLabel`: What a screen reader says; null says the `hintText`.
- `VoidCallback? onTap`: Opens the editor and puts focus in it.
- `TextEditingController? controller`: The text typed; the field makes its own when none is given, and never disposes one it was given.
- `ValueChanged<String>? onChanged`: Called with the text as they are typed.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard submits them.
- `VoidCallback? onCleared`: Called when the round clear empties it.
- `String? clearLabel`: What a screen reader says the round clear is; null is the shared text's Clear (`RawWidgetsLocalizations.clearButtonTooltip`).
- `FocusNode? focusNode`
- `bool autofocus = false`
- `Key? clearKey`: A key for the round clear (a test's or a walk's target).

Used with it: [`LedgerTextField`](form-field.md).

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class FindTitle extends StatefulWidget {
  const FindTitle({super.key});

  @override
  State<FindTitle> createState() => _FindTitleState();
}

class _FindTitleState extends State<FindTitle> {
  static const titles = ['Field notes', 'Field guide', 'Travel diary'];
  String query = '';
  bool searching = false;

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
        if (searching)
          LedgerTextField(
            labelText: 'Find a title',
            autofocus: true,
            onChanged: filter,
          )
        else
          LedgerSearchField(
            hintText: 'Search titles',
            onTap: () => setState(() => searching = true),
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
