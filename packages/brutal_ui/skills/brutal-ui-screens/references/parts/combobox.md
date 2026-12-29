# Combobox: `BrutalCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`BrutalSelect`](select.md) for a list short enough to look through.
- [`BrutalTagInput`](multi-select.md) for several answers.
- [`BrutalSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`BrutalCombobox<T>(…)`

- `Iterable<T> options = const []`: The three city suggestions.
- `RawOptionSearch<T>? search`: Finds the options for the text typed, in place of filtering `options`: a future for a search that takes time, which may fail.
- `Duration? debounceDuration`: How long typing rests before `search` runs; null runs it at every letter.
- `required String Function(T) displayStringForOption`: Each option's words.
- `T? value`: The option chosen.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `String? labelText`: Names the field.
- `String? hintText`: The grey words in the empty box.
- `String? helperText`: Help under the box.
- `String? errorText`: What is wrong, under the box in red.
- `Widget? label`: The label as a widget, over `labelText`; a `Text` reads as its text.
- `Widget? hint`: The hint as a widget, over `hintText`.
- `Widget? helper`: The help as a widget, over `helperText`.
- `Widget? error`: The error as a widget, over `errorText`; it marks the box as an error.
- `String? emptyText`: What the list says when nothing matches; null says the reader's word (`RawWidgetsLocalizations.noResultsLabel`, "No results").
- `bool requireSelection = true`: Whether only an option may stand in the box.
- `bool enabled = true`: Whether it takes input.
- `bool Function(T)? isOptionEnabled`: Whether an option may be taken; a disabled option stands grey in the list, the keys pass it by and neither a press nor Enter takes it.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          displayStringForOption: (name) => name,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
