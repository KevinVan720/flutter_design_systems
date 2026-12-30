# Combobox: `HyperCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`HyperSelect`](select.md) for a list short enough to look through.
- [`HyperTagInput`](multi-select.md) for several answers.
- [`HyperSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`HyperCombobox<T>(…)`

- `required Iterable<T> options`: The choices. Typing filters them.
- `required String Function(T) displayStringForOption`: The text of an option.
- `required ValueChanged<T>? onSelected`: Called with the chosen option.
- `T? value`: The chosen option, with a check in the list.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint in an empty field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field, which gets a red outline.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether the field can be used.
- `bool requireSelection = false`: Whether only one of the options is accepted. Any other text is removed when you leave the field.
- `bool Function(T)? isOptionEnabled`: Decides which options can be chosen.
- `TextEditingController? controller`: The controller of the text. By default the field has its own.
- `FocusNode? focusNode`: The focus node of the field.
- `HyperStyle? menuStyle`: The style of the list, over `HyperThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperCombobox<String>(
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
