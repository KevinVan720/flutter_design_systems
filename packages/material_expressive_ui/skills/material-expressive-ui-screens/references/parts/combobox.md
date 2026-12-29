# Combobox: `ExpressiveCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`ExpressiveSelect`](select.md) for a list short enough to look through.
- [`ExpressiveMultiSelect`](multi-select.md) for several answers.
- [`ExpressiveSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`ExpressiveCombobox<T>(…)`

- `required List<ExpressiveSelectOption<T>> options`: The three city suggestions.
- `ValueChanged<ExpressiveSelectOption<T>>? onSelected`: Commits the chosen city to the destination.
- `ValueChanged<String>? onChanged`: Told the text as the user types.
- `ValueChanged<String>? onSubmitted`: Told the text when the user submits it (Enter); the field keeps the focus.
- `ExpressiveComboboxFilter<T>? filter`: Which options the menu shows for the text typed; a case-insensitive "label contains the text" when null.
- `TextEditingController? controller`: The field's text.
- `FocusNode? focusNode`: The field's focus.
- `ExpressiveMenuController? menuController`: Opens and closes the menu from the app.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: The field's container: filled or outlined.
- `bool rounded = false`: Expressive's rounded field shape.
- `bool tonal = false`: Expressive's tonal field colours.
- `String? labelText`: Names the field.
- `String? hintText`: Shown in the field while it is empty.
- `Widget? leading`: A leading icon in the field.
- `String? helperText`: A line under the field.
- `String? errorText`: An error line under the field, in the error colours.
- `bool enabled = true`: Whether the combobox can be used.
- `bool autofocus = false`: Whether the field takes focus when it first appears.
- `TextInputType? keyboardType`: The keyboard the field asks for.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalizes.
- `double? menuMaxHeight`: The tallest the menu grows before it scrolls; the window bounds it otherwise.
- `String? semanticLabel`: What the combobox is called to assistive technology (`labelText` when null).
- `FormFieldValidator<String>? validator`: Checks the typed text when an enclosing `Form` validates (or as `autovalidateMode` says): the message it returns shows as the error, after `errorText`.
- `FormFieldSetter<String>? onSaved`: Told the typed text when an enclosing `Form` saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs on its own; on the `Form`'s word only when null.
- `WidgetBuilder? emptyBuilder`: What the menu says while the field holds text no option fits, in the menu's supporting text style and colour.

## Its pieces

`ExpressiveMenuController()`

`ExpressiveSelectOption<T>(value, label, …)`

- `T value`: What choosing the option reports.
- `String label`: The option's text: the field's text once chosen, what typing matches, and the menu's row unless `labelWidget` is given.
- `Widget? labelWidget`: The menu's row in place of `label`'s text (Material's `DropdownMenuEntry.labelWidget`); a `Text` is drawn in the menu's lettering, any other widget as given.
- `Widget? icon`: A leading glyph in the menu.
- `Widget? supportingText`: A second line under the label in the menu.
- `bool enabled = true`: Whether the option can be chosen.

`ExpressiveTextFieldKind`: `filled`, `outlined`

## Find a city

Type “Li” and choose Lisbon or Lima. The destination below the field changes when you accept a suggestion.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveCombobox<String>(
          labelText: 'Destination',
          options: const [
            ExpressiveSelectOption('Lima', 'Lima'),
            ExpressiveSelectOption('Lisbon', 'Lisbon'),
            ExpressiveSelectOption('Oslo', 'Oslo'),
          ],
          onSelected: (option) => setState(() => city = option.value),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
