# Combobox: `GlassComboBox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`GlassMenuPicker`](select.md) for a list short enough to look through.
- [`GlassTagInput`](multi-select.md) for several answers.
- [`GlassSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`GlassComboBox<T>(…)`

- `required Iterable<T> options`: What the list offers.
- `T? value`: The option chosen; its words stand in the field while nothing else is typed.
- `ValueChanged<T>? onSelected`: Called with the option taken.
- `String Function(T) labelOf = _words`: An option's words, in the field and in the list; its `toString` when null.
- `Widget? Function(T)? iconOf`: A small mark before an option's words in the list.
- `String? hintText`: Words shown while the field is empty.
- `bool requireSelection = false`: Whether only an option can stand in the field: other words go back to the chosen option's when the field is left.
- `GlassTextFieldStyle? fieldStyle`: The field: a white box with a line with a Mac's sizes and a soft grey capsule elsewhere when null; or as asked, also a capsule of glass or no box.
- `String? semanticLabel`: What a screen reader calls the field.
- `String? errorText`: What is wrong with the choice, in words under it, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassComboBox<String>(
          semanticLabel: 'Destination',
          hintText: 'Destination',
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
