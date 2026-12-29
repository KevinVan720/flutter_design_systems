# Combobox: `BacklitCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`BacklitSelect`](select.md) for a list short enough to look through.
- [`BacklitTagInput`](multi-select.md) for several answers.
- [`BacklitSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`BacklitCombobox<T>(…)`

- `required Iterable<T> options`: The options, filtered by what is typed.
- `required String Function(T) displayStringForOption`: An option's words.
- `required ValueChanged<T>? onSelected`: Called with the option chosen.
- `T? value`: The option chosen, marked in the list.
- `String? labelText`: Its name, above it.
- `String? hintText`: What shows while it is empty.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, under it.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it takes input.
- `bool requireSelection = false`: Whether the field keeps only an option's words when focus leaves.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen.
- `TextEditingController? controller`: The field's text; the combobox keeps its own when null.
- `FocusNode? focusNode`: The field's focus node.
- `BacklitStyle? menuStyle`: The list's look over `BacklitThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class FindCity extends StatefulWidget {
  const FindCity({super.key});

  @override
  State<FindCity> createState() => _FindCityState();
}

class _FindCityState extends State<FindCity> {
  String? city;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BacklitCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          displayStringForOption: (option) => option,
          value: city,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
