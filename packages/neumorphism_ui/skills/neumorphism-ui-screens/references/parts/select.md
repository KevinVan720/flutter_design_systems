# Select: `NeumorphicSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`NeumorphicRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`NeumorphicCombobox`](combobox.md) for a list long enough to search.
- [`NeumorphicMultiSelect`](multi-select.md) for several answers.

## How it is made

`NeumorphicSelect<T>(…)`

- `FocusNode? focusNode`: An optional focus node for the control; it uses its own when null.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `required List<NeumorphicMenuItem<T>> options`: Paper sizes in menu order.
- `T? value`: Currently committed paper size.
- `ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? labelText`: Visible name of the selection field.
- `String? hintText`: Text shown before an option has been selected.
- `String? helperText`: Supporting text beneath the input.
- `String? errorText`: An error message displayed beneath the input.

## Its pieces

`NeumorphicMenuItem<T>(value, …)`

- `T value`: The value returned when this entry is selected.
- `required Widget? label`: The text identifying this item or control.
- `Widget? icon`: The glyph displayed with the content.
- `Widget? note`: Supporting text displayed with the primary content.
- `bool enabled = true`: Whether the control accepts user interaction.
- `bool selected = false`: Whether this item is selected.
- `bool danger = false`: Whether this entry represents a destructive action: its text and glyph are in the danger colour, and one without a glyph has the warning mark.

`NeumorphicMenuItem<T>.divider(…)`: Creates a divider between two choices. Without `value`, `label`, `icon`, `note`, `enabled`, `selected`, `danger`.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            NeumorphicMenuItem('A4', label: Text('A4')),
            NeumorphicMenuItem('A5', label: Text('A5')),
            NeumorphicMenuItem('Letter', label: Text('Letter')),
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
