# Combobox: `MinimalCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`MinimalSelect`](select.md) for a list short enough to look through.
- [`MinimalMultiSelect`](multi-select.md) for several answers.
- [`MinimalSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`MinimalCombobox<T>(…)`

- `Iterable<T> options = const []`: The three city suggestions.
- `RawOptionSearch<T>? search`: Finds the options for the text typed, in place of filtering `options`: a future for a search that takes time, which may fail.
- `Duration? debounceDuration`: How long typing rests before `search` runs; null runs it at every letter.
- `String Function(T) displayStringForOption = _text`: An option's words: what the filter matches and the field shows.
- `T? value`: The option taken: checked in the list, and the field's text while it is not being edited.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `bool requireSelection = false`: Whether the field only ever holds an option's text.
- `String? labelText`: Names the field.
- `String? hintText`: What the empty field shows.
- `String? helperText`: A quiet line under the box; the `errorText` replaces it.
- `String? errorText`: The message under the box.
- `Widget? icon`: A glyph at the box's start (a search glass).
- `bool enabled = true`: Whether it takes input.
- `TextEditingController? controller`: The field's text, when the caller holds it.
- `FocusNode? focusNode`: The field's focus, when the caller holds it.
- `MinimalStyle? listStyle`: The list's panel style, over `components.menu`.
- `bool autofocus = false`

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalCombobox<String>(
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
