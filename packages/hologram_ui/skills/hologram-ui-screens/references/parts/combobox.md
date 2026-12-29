# Combobox: `HologramCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`HologramSelect`](select.md) for a list short enough to look through.
- [`HologramMultiSelect`](multi-select.md) for several answers.
- [`HologramSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`HologramCombobox<T>(…)`

- `required Iterable<T> options`: What it offers.
- `ValueChanged<T>? onSelected`: Called with the option taken.
- `T? value`: The option taken.
- `String Function(T) displayStringForOption = _words`: An option's words.
- `String? labelText`: Its label, over it.
- `String? hintText`: Its hint, in it while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it in the danger light.
- `bool requireSelection = false`: Whether words that match no option go back to the option taken when the field loses focus.
- `bool enabled = true`: Whether it takes words.
- `FocusNode? focusNode`: The focus node.
- `RawStyle? menuStyle`: Overrides for the panel and its rows, as `HologramMenu.style`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramCombobox<String>(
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
