# Combobox: `PolariscopeCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`PolariscopeSelect`](select.md) for a list short enough to look through.
- [`PolariscopeTagInput`](multi-select.md) for several answers.
- [`PolariscopeSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`PolariscopeCombobox<T>(…)`

- `required Iterable<T> options`: The options, filtered by what is typed.
- `required String Function(T) displayStringForOption`: An option's words.
- `required ValueChanged<T>? onSelected`: Called with the option chosen.
- `T? value`: The option chosen, marked in the list.
- `String? label`: Its name, above it.
- `String? hintText`: What shows while it is empty.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, under it.
- `bool enabled = true`: Whether it takes input.
- `bool requireSelection = false`: Whether the field keeps only an option's words when focus leaves.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen.
- `TextEditingController? controller`: The field's text; the combobox keeps its own when null.
- `FocusNode? focusNode`: The field's focus node.
- `PolariscopeStyle? menuStyle`: The style of its list, over `PolariscopeThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeCombobox<String>(
          label: 'Destination',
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
