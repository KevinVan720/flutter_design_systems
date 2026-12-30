# Combobox: `ComicCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`ComicSelect`](select.md) for a list short enough to look through.
- [`ComicMultiSelect`](multi-select.md) for several answers.
- [`ComicSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`ComicCombobox<T>(…)`

- `required List<T> options`: The three city suggestions.
- `String Function(T)? displayStringForOption`: An option's words in the field and in the list; `toString` when absent.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `String? labelText`: Names the field.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, under the field, as a text field shows it: its field takes the danger ink and says it is invalid.
- `String? initialValue`: Its starting text; the text of one of `options` start it on that option, taken.
- `int maxOptions = 6`: How many matches typed words show at most.
- `bool Function(T)? isOptionEnabled`: Whether an option can be taken; null: all can.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `RawOptionSearch<T>? search`: Finds the options for the typed words in place of matching `options`: ui_core's `RawCombobox.search`.
- `Duration? debounceDuration`: How long typing rests before `search` runs: one search a pause, not one a letter.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
