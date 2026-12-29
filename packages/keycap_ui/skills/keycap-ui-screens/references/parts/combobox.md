# Combobox: `KeycapCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`KeycapSelect`](select.md) for a list short enough to look through.
- [`KeycapTagInput`](multi-select.md) for several answers.
- [`KeycapSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`KeycapCombobox<T>(…)`

- `List<T> options = const []`: What can be chosen.
- `RawOptionSearch<T>? search`: Looks the text up instead of filtering `options`.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `ValueChanged<T>? onSelected`: Called with the option taken.
- `T? value`: The option chosen, ticked in the list.
- `String Function(T)? displayStringForOption`: An option's text; `toString` otherwise.
- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, in place of `labelText`'s text.
- `Widget? helper`: Help as a widget, in place of `helperText`'s.
- `Widget? error`: What is wrong as a widget, in place of `errorText`'s.
- `String? hintText`: What the well says while empty.
- `Widget? hint`: The hint as a widget, in place of `hintText`'s text.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `String? semanticLabel`: The field's name for a screen reader, when `labelText` is not shown.
- `Widget? empty`: What the list says when nothing fits; Keycap's "No results" when null.
- `bool requireSelection = false`: Whether leaving the field puts back the chosen option's text.
- `bool enabled = true`: Whether the field takes text.
- `TextEditingController? controller`: The text's controller; one you give is yours to dispose.
- `FocusNode? focusNode`: The field's focus node.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapCombobox<String>(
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
