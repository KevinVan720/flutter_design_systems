# Select: `OneSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`OneRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`OneCombobox`](combobox.md) for a list long enough to search.
- [`OneTagInput`](multi-select.md) for several answers.

## How it is made

`OneSelect<T>(…)`

- `required List<OneSelectItem<T>> items`: The choices. Each `OneSelectItem` has a value and a label.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the chosen value. Null disables the field.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint shown until something is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: An error message under the field. The line under the field turns red.
- `bool required = false`: Whether it has to be filled in.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `OneStyle? menuStyle`: The style of the menu, over `OneThemeData.menuStyle`.

## Its pieces

`OneSelectItem<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            OneSelectItem(value: 'A4', label: 'A4'),
            OneSelectItem(value: 'A5', label: 'A5'),
            OneSelectItem(value: 'Letter', label: 'Letter'),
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
