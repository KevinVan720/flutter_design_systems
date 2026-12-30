# Search field: `StudioSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`StudioCombobox`](combobox.md) for one answer in a form, from a long list.
- [`StudioCommandPalette`](command-palette.md) for finding a command by its name.
- [`StudioTextField`](text-field.md) for an answer that is kept.

## How it is made

`StudioSearchField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`
- `String? hintText`: Prompt shown before a query is entered.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Called when the text is submitted.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`
- `String? semanticLabel`: What a screen reader calls it; its `hintText` when null.
- `String? clearLabel`: The clear key's name; when null, the localized `RawWidgetsLocalizations.clearButtonTooltip` ("Clear").

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioSearchField(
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
