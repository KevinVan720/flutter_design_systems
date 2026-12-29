# Combobox: `ClayCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`ClaySelect`](select.md) for a list short enough to look through.
- [`ClayTagInput`](multi-select.md) for several answers.
- [`ClaySearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`ClayCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, filtered by the text typed.
- `RawOptionSearch<T>? search`: Finds the options for a query itself (a server's search), instead of filtering `options`.
- `T? value`: The option taken.
- `ValueChanged<T>? onSelected`: An option taken.
- `String Function(T)? displayStringForOption`: An option's words; null: its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether an option can be taken; null: all can.
- `bool requireSelection = false`: Whether the field must hold an option's words when it loses the focus.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `TextEditingController? controller`: The text, when the caller reads or sets them.
- `FocusNode? focusNode`
- `String? labelText`: The label above the field.
- `Widget? label`: The label above the field, as a widget: a `Text` takes Clay lettering.
- `String? hintText`: What the empty field says.
- `Widget? hint`: The hint in the empty field, as a widget.
- `String? helperText`: Help under the well.
- `Widget? helper`: Help under the field, as a widget.
- `String? errorText`: What is wrong, under the well.
- `Widget? error`: What is wrong, as a widget, in the danger text colour; it replaces the help.
- `bool enabled = true`: Whether it takes words.
- `String? semanticLabel`: What a screen reader calls it; null: `labelText`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayCombobox<String>(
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
