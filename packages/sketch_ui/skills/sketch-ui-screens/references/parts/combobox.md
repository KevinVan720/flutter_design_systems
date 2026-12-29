# Combobox: `SketchCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`SketchSelect`](select.md) for a list short enough to look through.
- [`SketchTagInput`](multi-select.md) for several answers.
- [`SketchSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`SketchCombobox<T>(…)`

- `required Iterable<T> options`: What it offers.
- `ValueChanged<T>? onSelected`: Called with the option taken.
- `T? value`: The option taken; its text fill the box.
- `String Function(T) displayStringForOption = _defaultLabel`: An option's label.
- `Widget Function(BuildContext, T)? optionBuilder`: What an option's row shows, in place of its text; the text still narrow the list and name the option to a screen reader.
- `String? labelText`: The label above it.
- `Widget? label`: What the field is, drawn over it in place of `labelText`.
- `String? hintText`: Text shown while it is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: Help under it.
- `Widget? helper`: Help under it, in place of `helperText`.
- `String? errorText`: What is wrong, under it.
- `Widget? error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `bool requireSelection = false`: Whether the text must end as one of `options`.
- `bool enabled = true`: Whether it takes input.
- `FocusNode? focusNode`: Its focus node.
- `SketchStyle? menuStyle`: Overrides for the list it opens, over `SketchThemeData.menuStyle`, as `SketchSelect.menuStyle` reads them.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchCombobox<String>(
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
