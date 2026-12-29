# Combobox: `CivicCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`CivicSelect`](select.md) for a list short enough to look through.
- [`CivicMultiSelect`](multi-select.md) for several answers.
- [`CivicSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`CivicCombobox<T>(…)`

- `Iterable<T> options = const []`: The three city suggestions.
- `RawOptionSearch<T>? search`: Finds the answers for the text typed, in place of narrowing `options`: a register looked up as the reader types.
- `String Function(T)? displayStringForOption`: An answer's words; null says its `toString`.
- `T? value`: The answer chosen, ticked in the list.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `String? labelText`: Names the field.
- `String? helperText`: How to answer.
- `String? errorText`: What to fix; null while the answer is fine.
- `String? hintText`: Shown in the box while it is empty.
- `TextEditingController? controller`: The text typed; the combobox's own when null, and never disposed when given.
- `FocusNode? focusNode`
- `bool enabled = true`: Whether it takes input.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicCombobox<String>(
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
