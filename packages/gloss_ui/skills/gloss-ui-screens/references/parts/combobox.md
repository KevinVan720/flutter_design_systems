# Combobox: `GlossCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`GlossSelect`](select.md) for a list short enough to look through.
- [`GlossTagInput`](multi-select.md) for several answers.
- [`GlossSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`GlossCombobox<T>(…)`

- `Iterable<T> options = const []`: The three city suggestions.
- `RawOptionSearch<T>? search`: Finds the options for a query itself (a server's search), instead of filtering `options`.
- `T? value`: The option taken.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `String Function(T)? displayStringForOption`: An option's words; null: its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether an option can be taken; null: all can.
- `bool requireSelection = false`: Whether the field must hold an option's words when it loses the focus.
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `TextEditingController? controller`: The text, when the caller reads or sets them; null: the field keeps its own.
- `FocusNode? focusNode`: The focus, when the caller moves it; null: the field keeps its own.
- `Widget? label`: Custom label content.
- `String? labelText`: Names the field.
- `Widget? hint`: Custom hint content.
- `String? hintText`: What the empty field says.
- `Widget? helper`: Custom helper content.
- `String? helperText`: Help under the well.
- `Widget? error`: Custom error content.
- `String? errorText`: What is wrong, under the well.
- `bool enabled = true`: Whether it takes input.
- `String? semanticLabel`: What a screen reader calls it; null: `labelText`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossCombobox<String>(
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
