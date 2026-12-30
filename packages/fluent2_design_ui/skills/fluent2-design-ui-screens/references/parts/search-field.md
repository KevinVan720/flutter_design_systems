# Search field: `Fluent2SearchBox`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`Fluent2Combobox`](combobox.md) for one answer in a form, from a long list.
- [`Fluent2TextField`](text-field.md) for an answer that is kept.

## How it is made

`Fluent2SearchBox(…)`

- `String? value`: The text it starts with; null starts empty.
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`
- `VoidCallback? onClear`: Called when the clear button empties it.
- `TextEditingController? controller`
- `FocusNode? focusNode`
- `String? hintText`: Prompt shown before a query is entered.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in its place in the placeholder's type and text colour; `hintText` (or a `Text`'s words) still names the field to a screen reader.
- `String? semanticLabel`: The spoken name; null says `hintText`.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`
- `Fluent2InputSize size = Fluent2InputSize.medium`: Fluent's `size`: how large it is drawn.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2SearchBox(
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
