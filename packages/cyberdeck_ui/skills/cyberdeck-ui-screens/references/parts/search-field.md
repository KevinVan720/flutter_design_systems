# Search field: `CyberdeckSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`CyberdeckCombobox`](combobox.md) for one answer in a form, from a long list.
- [`CyberdeckCommandPalette`](command-palette.md) for finding a command by its name.
- [`CyberdeckTextField`](text-field.md) for an answer that is kept.

## How it is made

`CyberdeckSearchField(…)`

- `TextEditingController? controller`: Optional external editing controller.
- `FocusNode? focusNode`: Optional external focus node.
- `String? labelText`: Optional label above the field.
- `String? hintText`: Placeholder text; defaults to localized search hint.
- `Widget? label`: The label above the field, any widget, in place of `labelText`.
- `Widget? hint`: The placeholder, any widget, in place of `hintText`.
- `ValueChanged<String>? onChanged`: Called as the query changes.
- `ValueChanged<String>? onSubmitted`: Called when the user submits.
- `bool enabled = true`: Whether input is enabled.
- `bool autofocus = false`: Whether to take focus immediately.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckSearchField(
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
