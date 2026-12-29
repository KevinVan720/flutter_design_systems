# Select: `MinimalSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`MinimalRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`MinimalCombobox`](combobox.md) for a list long enough to search.
- [`MinimalMultiSelect`](multi-select.md) for several answers.

## How it is made

`MinimalSelect<T>(…)`

- `required String labelText`: Visible name of the selection field.
- `Widget? label`: The row's label as a widget, drawn in `labelText`'s place in the label's type and colour; `labelText` stays what a screen reader hears.
- `required T? value`: Currently committed paper size.
- `required List<MinimalSelectOption<T>> options`: Paper sizes in menu order.
- `ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `MinimalSelectPresentation presentation = MinimalSelectPresentation.menu`: Where the choices open: a menu or a sheet.
- `String? hintText`: What the row prints while nothing is chosen.
- `Widget? hint`: The hint as a widget, drawn in `hintText`'s place while nothing is chosen; `hintText` (else "Choose") stays what a screen reader hears.
- `Widget? icon`: A glyph before the label, the property-row register.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `String? errorText`: What is wrong, under the row in the destructive colour, as a `MinimalFormField` prints it; the row's rule and focus ring turn destructive and it is heard as invalid.
- `bool invalid = false`: Whether the choice is wrong with no message of its own (shadcn/ui's `aria-invalid` on the trigger): the rule and the focus ring in the destructive colour, heard as invalid.

## Its pieces

`MinimalSelectOption<T>(value, label, …)`

- `T value`: What choosing this option reports.
- `String label`: What it says: the text drawn, heard and found by a letter key.
- `Widget? labelWidget`: A widget drawn in `label`'s place (as Flutter's `DropdownMenuEntry.labelWidget`), in the menu, the sheet and the row; `label` stays what a screen reader hears.
- `Widget? subtitle`: A line under the label, in the sheet's list (a menu prints labels only).
- `bool enabled = true`: Whether it can be chosen.
- `Widget? icon`: A glyph before the label.

`MinimalSelectPresentation`: `menu`, `sheet`

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            MinimalSelectOption('A4', 'A4'),
            MinimalSelectOption('A5', 'A5'),
            MinimalSelectOption('Letter', 'Letter'),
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
