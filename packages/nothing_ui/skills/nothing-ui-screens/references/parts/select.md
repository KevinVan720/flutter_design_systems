# Select: `NothingSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`NothingRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`NothingCombobox`](combobox.md) for a list long enough to search.
- [`NothingTagInput`](multi-select.md) for several answers.

## How it is made

`NothingSelect<T>(…)`

- `required List<NothingSelectItem<T>> items`: The choices. Each `NothingSelectItem` has a value and a label.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the chosen value. Null disables the field.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint shown until something is chosen.
- `String? helperText`: A line of help under the field.
- `String? errorText`: An error message under the field. The edge turns red.
- `bool required = false`: Whether a choice has to be made. The name gets a star.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `NothingStyle? menuStyle`: The style of the menu, over `NothingThemeData.menuStyle`.

`NothingSelect<T>.pill(…)`: A round button that shows `value` and opens the options. Also takes `String? semanticLabel`. Without `labelText`, `helperText`, `errorText`, `required`.

## Its pieces

`NothingSelectItem<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            NothingSelectItem(value: 'A4', label: 'A4'),
            NothingSelectItem(value: 'A5', label: 'A5'),
            NothingSelectItem(value: 'Letter', label: 'Letter'),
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
