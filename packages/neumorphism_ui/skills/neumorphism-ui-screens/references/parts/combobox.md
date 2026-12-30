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
- `RawOptionSearch<T>? search`: Finds the options for what is typed, in place of `options`, such as on a server.
- `Duration? debounceDuration`: How long to wait after typing before `search` is called; null doesn't wait.
- `String? labelText`: Names the field.
- `String? hintText`: Shown while it is empty.
- `T? value`: The chosen option.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `String Function(T)? displayStringForOption`: The text of an option; null uses its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.
- `bool requireSelection = false`: Whether it can only hold an option, and not other text.
- `String? errorText`: The error text under it.
- `String? helperText`: The help text under it.
- `bool enabled = true`: Whether it can be used.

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
