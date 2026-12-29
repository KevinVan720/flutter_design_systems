# Search field: `NeumorphicSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`NeumorphicCombobox`](combobox.md) for one answer in a form, from a long list.
- [`NeumorphicCommand`](command-palette.md) for finding a command by its name.
- [`NeumorphicTextField`](text-field.md) for an answer that is kept.

## How it is made

`NeumorphicSearchField(…)`

- `required String hintText`: Prompt shown before a query is entered.
- `String? labelText`: The text identifying this item or control.
- `TextEditingController? controller`: An optional externally owned text controller.
- `FocusNode? focusNode`: An optional externally owned focus node.
- `bool autofocus = false`: Whether to request focus when first attached.
- `bool enabled = true`: Whether the control accepts user interaction.
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Called when the user submits the current text.
- `String? clearLabel`: The accessible label of the clear action; null uses localizations.
- `VoidCallback? onEditingComplete`: Called when the user finishes editing.
- `String? errorText`: An error message displayed beneath the input.
- `List<TextInputFormatter>? inputFormatters`: Formatters applied to user edits in order.
- `Iterable<String>? autofillHints`: Autofill purposes supplied to the platform text input.
- `TextInputType? keyboardType`: The keyboard layout requested from the platform.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicSearchField(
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
