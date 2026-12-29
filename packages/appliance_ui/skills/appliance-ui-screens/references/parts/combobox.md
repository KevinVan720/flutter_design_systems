# Combobox: `ApplianceCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`ApplianceSelect`](select.md) for a list short enough to look through.
- [`ApplianceTagInput`](multi-select.md) for several answers.
- [`ApplianceSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`ApplianceCombobox<T>(…)`

- `List<T> options = const []`: The three city suggestions.
- `RawOptionSearch<T>? search`: Looks the text up instead of filtering `options`.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `T? value`: The option chosen, its lamp lit in the list.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `String Function(T)? displayStringForOption`: An option's words; `toString` otherwise.
- `String? labelText`: Names the field.
- `String? hintText`: What the well says while it is empty.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `Widget? label`: The label as a widget, drawn over `labelText`: a `Text` keeps the label's lettering, any other widget is drawn as given.
- `Widget? hint`: The hint as a widget, drawn over `hintText` while the field is empty: a `Text` in the hint's print, any other widget as given.
- `Widget? helper`: The help as a widget, drawn over `helperText`: a `Text` in the help's print, any other widget as given.
- `Widget? error`: The error as a widget, drawn over `errorText` beside the fault lamp; given, the field is in error.
- `String? semanticLabel`: The field's name for a screen reader, when `labelText` is not shown.
- `String? emptyLabel`: What the list says when nothing fits the text; null reads the reader's words ("No results").
- `bool requireSelection = false`: Whether leaving the field puts back the chosen option's words.
- `bool enabled = true`: Whether the field takes words.
- `TextEditingController? controller`: The text's controller; one you give is yours to dispose.
- `FocusNode? focusNode`

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceCombobox<String>(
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
