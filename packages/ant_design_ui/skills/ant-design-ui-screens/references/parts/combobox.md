# Combobox: `AntAutoComplete`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`AntSelect`](select.md) for a list short enough to look through.
- [`AntMultiSelect`](multi-select.md) for several answers.
- [`AntSearch`](search-field.md) for narrowing a list on the page.

## How it is made

`AntAutoComplete<T>(…)`

- `required ValueChanged<T>? onSelected`: Called with the choice made.
- `Iterable<T> options = const []`: The choices.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the choices for what is typed, in place of matching `options`. The list says that they are on their way, or that they did not come.
- `Duration? debounceDuration`: How long typing has to rest before `search` runs; at every letter when null.
- `String Function(T) displayStringForOption = _words`: A choice's words.
- `String? Function(T)? descriptionOf`: A line under a choice's words in the list.
- `Widget? Function(T)? iconOf`: An icon before a choice's words in the list.
- `T? value`: The one chosen.
- `String? labelText`: Its name, over it.
- `String? hintText`: What stands in it while it is empty.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `String? semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.
- `Widget? prefix`: What stands before the text: an icon.
- `bool allowClear = false`: Whether a cross empties it once there is something in it.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `bool requireSelection = false`: Whether words that are no choice go again as the field is left.
- `bool Function(T)? isOptionEnabled`: Whether a choice can be made; all can when null.
- `AntSize? size`: How large it is; its form's size when null, and the middle one outside one.
- `AntFieldVariant? variant`: How its box looks; as its form says when null.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `AntStyle? popupStyle`: The list's look over `AntThemeData.dropdownStyle`.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntAutoComplete<String>(
          labelText: 'Destination',
          hintText: 'Lima, Lisbon or Oslo',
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
