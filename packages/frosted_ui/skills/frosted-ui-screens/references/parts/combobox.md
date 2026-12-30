# Combobox: `FrostedCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`FrostedSelect`](select.md) for a list short enough to look through.
- [`FrostedMultiSelect`](multi-select.md) for several answers.
- [`FrostedSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`FrostedCombobox<T>(…)`

- `String? labelText`: Names the field.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `Iterable<T> options = const []`: The three city suggestions.
- `FutureOr<Iterable<T>> Function(String)? search`: Fetches the matches for a query, in place of filtering `options`.
- `Duration? debounceDuration`: How long typing rests before `search` runs: a search per pause, not per letter.
- `T? value`: The chosen option.
- `ValueChanged<T>? onSelected`: Commits the chosen city to the destination.
- `bool Function(T)? isOptionEnabled`: Whether an option can be taken; null: every one can.
- `String Function(T) displayStringForOption = _plain`: An option's words.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`: The help text under it.
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `bool requireSelection = false`: Whether only an option may stand in the field.
- `TextEditingController? controller`: The text's controller, when the caller holds it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `double maxListHeight = 300`: The tallest the list stands before it scrolls.
- `bool autofocus = false`

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedCombobox<String>(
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
