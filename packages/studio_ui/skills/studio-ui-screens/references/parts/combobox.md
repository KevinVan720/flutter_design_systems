# Combobox: `StudioCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`StudioSelect`](select.md) for a list short enough to look through.
- [`StudioTagInput`](multi-select.md) for several answers.
- [`StudioSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`StudioCombobox<T>(…)`

- `Iterable<T> options = const []`: The three city suggestions.
- `RawOptionSearch<T>? search`: Finds the options for the text typed, in place of filtering `options` (a lookup on a server).
- `Duration? debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `required String Function(T) labelOf`: Each option's text.
- `Widget Function(BuildContext, T)? optionBuilder`: An option's text in the list, in place of `labelOf`'s (which stays its name for typing and a screen reader): a `Text` in the row's lettering, or any widget.
- `T? value`: The option chosen.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `String? labelText`: Names the field.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `Widget? helper`: The note under it as a widget, in `helperText`'s place (the widget wins).
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `String? emptyText`: What the list says when nothing matches; when null, the localized `StudioLocalizations.comboboxEmptyLabel` ("Nothing matches").
- `bool requireSelection = true`: Whether only an option may stand in it.
- `bool enabled = true`: Whether it can be used.
- `bool Function(T)? isOptionEnabled`: Whether `option` may be taken.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          labelOf: (name) => name,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
