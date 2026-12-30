# Search field: `SpectrumSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`SpectrumComboBox`](combobox.md) for one answer in a form, from a long list.
- [`showSpectrumCommandPalette`](command-palette.md) for finding a command by its name.
- [`SpectrumTextField`](text-field.md) for an answer that is kept.

## How it is made

`SpectrumSearchField(…)`

- `TextEditingController? controller`: The controller of the text. By default the field has its own.
- `FocusNode? focusNode`: The focus node of the field.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint in an empty field.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `String? semanticLabel`: The name of the field for a screen reader. Without a label it is "Search".
- `ValueChanged<String>? onChanged`: Called with the text as it changes. The text is empty when it is cleared.
- `ValueChanged<String>? onSubmitted`: Called when the search key on the keyboard is pressed.
- `bool enabled = true`: Whether the field can be used.
- `bool autofocus = false`: Whether it takes the focus when it appears.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumSearchField(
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
