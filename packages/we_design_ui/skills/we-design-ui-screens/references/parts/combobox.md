# Combobox: `WeCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`WeSelect`](select.md) for a list short enough to look through.
- [`WeTagInput`](multi-select.md) for several answers.
- [`WeSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`WeCombobox<T>(…)`

- `Iterable<T> options = const []`: The choices.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the choices for what is typed, in place of matching `options`. The list says that they are on their way, or that they did not come.
- `Duration? debounceDuration`: How long typing has to rest before `search` runs; at every letter when null.
- `String Function(T) displayStringForOption = _words`: The words of a choice; typing is matched with them.
- `required ValueChanged<T>? onSelected`: Called with the choice made; null turns the list off.
- `T? value`: The choice that holds.
- `String? labelText`: Its name, before what is in it.
- `String? hintText`: Words in the empty field.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `bool requireSelection = false`: Whether text that is no choice goes back to the last one when the field loses the focus.
- `bool Function(T)? isOptionEnabled`: Whether a choice can be made; all can when null.
- `TextEditingController? controller`: Its text; its own when null.
- `FocusNode? focusNode`: Its focus; its own when null.
- `WeStyle? menuStyle`: The list's look over `WeThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          displayStringForOption: (option) => option,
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
