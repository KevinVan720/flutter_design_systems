# Combobox: `PixelCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`PixelSelect`](select.md) for a list short enough to look through.
- [`PixelTagInput`](multi-select.md) for several answers.
- [`PixelSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`PixelCombobox<T>(…)`

- `required Iterable<T> options`: What it suggests as you type.
- `ValueChanged<T>? onSelected`: Called with the option taken.
- `T? value`: The option chosen, checked in the list.
- `String Function(T) displayStringForOption = _words`: An option's words.
- `String? labelText`: The words over the well.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool requireSelection = false`: Whether only an option may stand in the well.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `PixelStyle? menuStyle`: Overrides, over `PixelThemeData.menuStyle`, for the suggestions' window and rows, as `PixelMenuWindow.style` and `PixelMenuRow.style` read them.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          onSelected: (option) => setState(() => city = option),
        ),
        const PixelGapY(6),
        PixelText(
          city == null ? 'No destination chosen' : 'Destination: $city',
        ),
      ],
    ),
  );
}
```
