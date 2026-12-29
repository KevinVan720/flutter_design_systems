# Combobox: `CyberdeckCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`CyberdeckSelect`](select.md) for a list short enough to look through.
- [`CyberdeckTagInput`](multi-select.md) for several answers.
- [`CyberdeckSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`CyberdeckCombobox<T>(…)`

- `required Iterable<T> options`: Candidate options.
- `ValueChanged<T>? onSelected`: Called when an option is chosen.
- `T? value`: Current selected value.
- `String Function(T) displayStringForOption = RawAutocomplete.defaultStringForOption`: Formats an option as display text.
- `String? labelText`: Optional label above the field.
- `String? hintText`: Placeholder hint.
- `String? errorText`: What is wrong, under the field; it draws the field in error and says it is invalid.
- `Widget? label`: The label above the field, any widget, in place of `labelText`.
- `Widget? hint`: The placeholder, any widget, in place of `hintText`.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds an option's row content, in the row's states (its fill and text colour stay the look's); null: `displayStringForOption`'s words.
- `CyberdeckStyle? menuStyle`: Overrides for its list, over `CyberdeckThemeData.menuStyle`, as `CyberdeckMenu.style`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckCombobox<String>(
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
