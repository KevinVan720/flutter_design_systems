# Combobox: `Fluent2Combobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`Fluent2Select`](select.md) for a list short enough to look through.
- [`Fluent2MultiSelect`](multi-select.md) for several answers.
- [`Fluent2SearchBox`](search-field.md) for narrowing a list on the page.

## How it is made

`Fluent2Combobox<T>(…)`

- `required List<Fluent2Option<T>> options`: The three city suggestions.
- `required T? value`: The chosen option's value; null leaves the field empty.
- `required ValueChanged<T>? onChanged`: Commits the chosen city to the destination.
- `String? semanticLabel`: Names the field.
- `String? hintText`: The text shown while it is empty.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in its place in the placeholder's type and text colour; `hintText` (or a `Text`'s words) still names the field to a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`
- `Fluent2InputSize size = Fluent2InputSize.medium`: Fluent's `size`: how large it is drawn.
- `bool invalid = false`
- `String? empty`: What the list says when nothing matches the typed words; null is `RawWidgetsLocalizations.noResultsLabel`.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `FutureOr<Iterable<Fluent2Option<T>>> Function(String)? search`: Finds the options for the typed words, in place of filtering `options`: an app's own search, at once or on its way.
- `Duration? debounceDuration`: How long typing rests before `search` runs: one search a pause, not one a letter.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

`Fluent2Option<T>(value, label, …)`

- `T value`: The value the option stands for.
- `String label`: The option's words.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `Widget? icon`: The glyph before `label`; null shows none.
- `String? secondary`: Quieter words at the option's end; null shows none.
- `bool enabled = true`: False draws the option disabled; it cannot be chosen.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Combobox<String>(
          semanticLabel: 'Destination',
          options: const [
            Fluent2Option('Lima', 'Lima'),
            Fluent2Option('Lisbon', 'Lisbon'),
            Fluent2Option('Oslo', 'Oslo'),
          ],
          value: city,
          onChanged: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
