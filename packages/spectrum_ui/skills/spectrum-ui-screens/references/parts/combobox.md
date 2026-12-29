# Combobox: `SpectrumComboBox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`SpectrumPicker`](select.md) for a list short enough to look through.
- [`SpectrumTagInput`](multi-select.md) for several answers.
- [`SpectrumSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`SpectrumComboBox<T>(…)`

- `required ValueChanged<T>? onSelected`: Called with the chosen option.
- `Iterable<T> options = const []`: The choices. Typing filters them.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the choices for the typed text itself, for example on a server. The list says while they load, and offers "Try again" if they do not come.
- `Duration? debounceDuration`: How long typing pauses before `search` runs. By default it runs at every letter.
- `String Function(T) displayStringForOption = _words`: The text of an option.
- `String? Function(T)? descriptionOf`: A line under a choice's words in the list.
- `Widget? Function(T)? iconOf`: An icon before a choice's words in the list.
- `T? value`: The chosen option, with a check in the list.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint in an empty field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The outline turns red.
- `bool required = false`: Whether a choice has to be made.
- `bool enabled = true`: Whether the field can be used.
- `bool requireSelection = false`: Whether only one of the options is accepted. Any other text is removed when you leave the field.
- `bool Function(T)? isOptionEnabled`: Decides which options can be chosen.
- `SpectrumSize? size`: How large it is; its form's size when null, and medium outside one.
- `TextEditingController? controller`: The controller of the text. By default the field has its own.
- `FocusNode? focusNode`: The focus node of the field.
- `SpectrumStyle? menuStyle`: The list's look over `SpectrumThemeData.menuStyle`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumComboBox<String>(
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
