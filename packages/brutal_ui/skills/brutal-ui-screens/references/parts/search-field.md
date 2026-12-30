# Search field: `BrutalSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`BrutalCombobox`](combobox.md) for one answer in a form, from a long list.
- [`BrutalCommandPalette`](command-palette.md) for finding a command by its name.
- [`BrutalTextField`](text-field.md) for an answer that is kept.

## How it is made

`BrutalSearchField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`
- `String? labelText`: The label above it.
- `String? hintText`: Prompt shown before a query is entered.
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's search key is pressed.
- `bool autofocus = false`
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: What a screen reader calls it when `labelText` is not the name; the hint otherwise.
- `String? clearLabel`: The clear button's name; null says the reader's word (`RawWidgetsLocalizations.clearButtonTooltip`, "Clear").
- `VoidCallback? onEditingComplete`: Called when the search key finishes the edit, in place of the platform's.
- `Widget Function(Widget)? decorate`: Wraps the editable in your own semantics in place of the field's name (`BrutalTextField.decorate`).

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalSearchField(
          labelText: 'Find a title',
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
