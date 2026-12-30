# Select: `StreamlineSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`StreamlineRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`StreamlineCombobox`](combobox.md) for a list long enough to search.
- [`StreamlineMultiSelect`](multi-select.md) for several answers.

## How it is made

`StreamlineSelect<T>(…)`

- `required List<StreamlineSelectItem<T>> items`: The choices: each a `StreamlineSelectItem` with a value and a label.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Receives the chosen value; null turns the field off.
- `String? label`: The field's name, over its window.
- `String? hintText`: Words in the window while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: An error under the field; the red jewel at the window's end lights.
- `FocusNode? focusNode`: The focus node; null creates one.
- `StreamlineStyle? menuStyle`: The style of its list, over `StreamlineThemeData.menuStyle`.

## Its pieces

`StreamlineSelectItem<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineSelect<String>(
          label: 'Paper size',
          value: paper,
          items: const [
            StreamlineSelectItem(value: 'A4', label: 'A4'),
            StreamlineSelectItem(value: 'A5', label: 'A5'),
            StreamlineSelectItem(value: 'Letter', label: 'Letter'),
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
