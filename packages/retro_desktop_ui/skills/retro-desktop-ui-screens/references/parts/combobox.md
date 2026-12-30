# Combobox: `RetroDesktopCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`RetroDesktopSelect`](select.md) for a list short enough to look through.
- [`RetroDesktopSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`RetroDesktopCombobox<T>(…)`

- `List<T> options = const []`: The three city suggestions.
- `RawOptionSearch<T>? search`: Finds the options for the text typed, in place of `options`; it may take time (a future) and fail.
- `Duration? debounceDuration`: How long typing rests before `search` runs; null (the default) runs it at every change.
- `String Function(T)? displayString`: Each option's text; null uses its `toString`.
- `Widget Function(BuildContext, T, Set<WidgetState>)? optionBuilder`: An option as a widget, drawn in its row of the list in `displayString`'s place (a `Text` in the row's capitals); `displayString` stays what the box shows and a screen reader reads.
- `T? value`: The chosen option.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `String? labelText`: Names the field.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `bool requireSelection = false`: Whether the box keeps only an option (it clears free text on leaving).
- `bool enabled = true`: Whether it can be used.
- `TextEditingController? controller`
- `FocusNode? focusNode`
- `bool autofocus = false`

Used with it: [`RetroDesktopSurface`](page.md).

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopCombobox<String>(
            labelText: 'Destination',
            options: const ['Lima', 'Lisbon', 'Oslo'],
            value: city,
            onSelected: (option) => setState(() => city = option),
          ),
          const SizedBox(height: 12),
          Text(city == null ? 'No destination chosen' : 'Destination: $city'),
        ],
      ),
    ),
  );
}
```
