# Select: `ExpressiveSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`ExpressiveRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`ExpressiveCombobox`](combobox.md) for a list long enough to search.
- [`ExpressiveMultiSelect`](multi-select.md) for several answers.

## How it is made

`ExpressiveSelect<T>(…)`

- `required List<ExpressiveSelectOption<T>> options`: Paper sizes in menu order.
- `required T? value`: Currently committed paper size.
- `required ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: The field's container: filled or outlined.
- `bool rounded = false`: Expressive's rounded field shape.
- `bool tonal = false`: Expressive's tonal field colours.
- `String? labelText`: Visible name of the selection field.
- `String? hintText`: Shown in the field while nothing is chosen.
- `Widget? leading`: A leading icon in the field.
- `String? helperText`: A line under the field.
- `String? errorText`: An error line under the field, in the error colours.
- `bool enabled = true`: Whether the select can be used (a null `onChanged` disables it too).
- `FocusNode? focusNode`: The field's focus.
- `ExpressiveMenuController? controller`: Opens and closes the menu from the app.
- `double? menuMaxHeight`: The tallest the menu grows before it scrolls; the window bounds it otherwise.
- `String? semanticLabel`: What the select is called to assistive technology (`labelText` when null).
- `FormFieldValidator<T>? validator`: Checks the chosen value when an enclosing `Form` validates (or as `autovalidateMode` says): the message it returns shows as the error, after `errorText`.
- `FormFieldSetter<T>? onSaved`: Told the chosen value when an enclosing `Form` saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs on its own; on the `Form`'s word only when null.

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

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});

  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  String paper = 'A4';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpressiveSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            ExpressiveSelectOption('A4', 'A4'),
            ExpressiveSelectOption('A5', 'A5'),
            ExpressiveSelectOption('Letter', 'Letter'),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}
```
