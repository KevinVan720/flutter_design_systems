# Combobox: `LedgerCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`LedgerSelect`](select.md) for a list short enough to look through.
- [`LedgerMultiSelect`](multi-select.md) for several answers.
- [`LedgerSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`LedgerCombobox<T>(…)`

- `Iterable<T> options = const []`: The three city suggestions.
- `RawOptionSearch<T>? search`: Finds the options for the text typed, in place of filtering `options`; it may take time and fail.
- `Duration? debounceDuration`: How long typing rests before `search` runs; null: at every change.
- `String? labelText`: Names the field.
- `String? hintText`: Text in the tertiary text colour while it is empty.
- `String? helperText`: The note under the rule.
- `String? errorText`: What is wrong, in the vermilion; it replaces `helperText`.
- `T? value`: The option taken, ticked on the paper.
- `String Function(T)? displayStringForOption`: Each option's text; null: its `toString`.
- `String? Function(T)? noteOf`: A note at an option's end, in the mono; null: none.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `bool requireSelection = false`: Whether the text must be an option's.
- `TextEditingController? controller`: Its text; null: its own.
- `FocusNode? focusNode`
- `bool enabled = true`: Whether it takes text.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerCombobox<String>(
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
