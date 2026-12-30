# Select: `AntSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`AntRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`AntAutoComplete`](combobox.md) for a list long enough to search.
- [`AntMultiSelect`](multi-select.md) for several answers.

## How it is made

`AntSelect<T>(…)`

- `required List<AntSelectOption<T>> options`: The choices, in order.
- `required T? value`: The one chosen; null for none yet.
- `required ValueChanged<T>? onChanged`: Called with the choice made; null turns it off.
- `String? labelText`: Its name, over it.
- `String? hintText`: What stands in it while nothing is chosen.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it must be filled in.
- `Widget? prefix`: What stands before the choice: an icon, a word.
- `AntSize? size`: How large it is; its form's size when null, and the middle one outside one.
- `AntFieldVariant? variant`: How its box looks; as its form says when null.
- `bool popupMatchesWidth = true`: Whether the list is as wide as the field; as wide as its longest row otherwise.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `AntStyle? popupStyle`: The style of the list, over `AntThemeData.dropdownStyle`.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSelectOption<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: The label.
- `String? description`: A second line below the label in the list.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.

`AntSize`: `small`, `middle`, `large`

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            AntSelectOption(value: 'A4', label: 'A4'),
            AntSelectOption(value: 'A5', label: 'A5'),
            AntSelectOption(value: 'Letter', label: 'Letter'),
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
