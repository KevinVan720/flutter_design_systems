# Combobox: `LacquerCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`LacquerSelect`](select.md) for a list short enough to look through.
- [`LacquerTagInput`](multi-select.md) for several answers.
- [`LacquerSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`LacquerCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, filtered by the text typed.
- `RawOptionSearch<T>? search`: Finds the options for a query itself (a server's search), in place of filtering `options`.
- `T? value`: The option taken.
- `ValueChanged<T>? onSelected`: Called with the option taken.
- `String Function(T)? displayStringForOption`: An option's label; null: its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether an option can be taken; null: all can.
- `bool requireSelection = false`: Whether the field must hold an option's text when it loses the focus.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `TextEditingController? controller`: Its text, when the caller reads or sets them.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Text shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it.
- `bool enabled = true`: Whether it takes input.
- `String? semanticLabel`: Its name to a screen reader; null: `labelText`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerCombobox<String>(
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
