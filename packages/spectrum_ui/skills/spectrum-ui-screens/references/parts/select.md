# Select: `SpectrumPicker`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`SpectrumRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`SpectrumComboBox`](combobox.md) for a list long enough to search.
- [`SpectrumTagInput`](multi-select.md) for several answers.

## How it is made

`SpectrumPicker<T>(…)`

- `required List<SpectrumPickerItem<T>> items`: The choices. Each `SpectrumPickerItem` has a value and a label, and can have a description and an icon.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the chosen value. Null disables the field.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint shown until something is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: An error message under the field. The outline turns red.
- `bool required = false`: Whether it must be filled in.
- `bool quiet = false`: Whether it is only words with an arrow, for a toolbar or a line of text.
- `SpectrumSize? size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `SpectrumStyle? menuStyle`: The style of the list, over `SpectrumThemeData.menuStyle`.

## Its pieces

`SpectrumPickerItem<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: The label.
- `String? description`: A second line below the label, in the menu.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumPicker<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            SpectrumPickerItem(value: 'A4', label: 'A4'),
            SpectrumPickerItem(value: 'A5', label: 'A5'),
            SpectrumPickerItem(value: 'Letter', label: 'Letter'),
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
