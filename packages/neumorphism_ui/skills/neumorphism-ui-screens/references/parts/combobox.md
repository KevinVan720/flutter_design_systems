# Combobox: `NeumorphicCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`NeumorphicSelect`](select.md) for a list short enough to look through.
- [`NeumorphicMultiSelect`](multi-select.md) for several answers.
- [`NeumorphicSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`NeumorphicCombobox<T>(…)`

- `required List<T> options`: The three city suggestions.
- `RawOptionSearch<T>? search`: Finds the options for what is typed, in place of filtering `options`: a search over the network or a database.
- `Duration? debounceDuration`: How long typing rests before `search` runs; null runs it at every change.
- `String? labelText`: Names the field.
- `String? hintText`: Placeholder text.
- `T? value`: The current choice.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `String Function(T)? displayStringForOption`: An option's text; `toString` by default.
- `bool Function(T)? isOptionEnabled`: Whether an option can be taken; one that cannot is shown out of use, and the keys pass over it.
- `bool requireSelection = false`: Whether the field must hold one of `options` when focus leaves it.
- `String? errorText`: Validation text; non-null marks the field invalid.
- `String? helperText`: Supporting text under the field.
- `bool enabled = true`: Whether the field takes input.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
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
